defmodule BrusselsWtf.Processors.OpenAICompatibleCoverageTest do
  use BrusselsWtf.DataCase, async: false
  alias BrusselsWtf.Council
  alias BrusselsWtf.Council.CoverageExecution
  alias BrusselsWtf.Processors.OpenAICompatibleCoverage, as: Provider

  @endpoint "https://gateway.example.test:8467/v1/chat/completions"
  @models [
    "opencode-go/deepseek-v4.1-flash",
    "codex-lb/gpt-6-astra"
  ]

  setup do
    old = Application.get_env(:brussels_wtf, Provider)
    old_generation = Application.get_env(:brussels_wtf, :coverage_generation)
    old_processor = Application.get_env(:brussels_wtf, :coverage_processor)

    Application.put_env(:brussels_wtf, :coverage_generation, %{
      mode: :paid,
      backfill_enabled: false,
      monthly_budget_cents: nil
    })

    Application.put_env(:brussels_wtf, :coverage_processor, Provider)

    Application.put_env(:brussels_wtf, Provider,
      endpoint_url: @endpoint,
      api_key: "secret-gateway-token",
      models: @models,
      concurrency: 2,
      timeout_ms: 30_000,
      plug: {Req.Test, Provider}
    )

    on_exit(fn ->
      restore(:coverage_generation, old_generation)
      restore(:coverage_processor, old_processor)
      restore(Provider, old)
    end)

    :ok
  end

  defp restore(key, nil), do: Application.delete_env(:brussels_wtf, key)
  defp restore(key, value), do: Application.put_env(:brussels_wtf, key, value)

  test "metadata declares network use, excludes api_key from config_hash, and reserves 1 cent" do
    metadata = Provider.metadata()
    assert metadata.processor_name == "openai-compatible-coverage"
    assert metadata.provider_category == "openai_compatible"
    assert metadata.billing_mode == :paid
    assert metadata.network_access == :network
    assert metadata.model == Enum.join(@models, " -> ")
    assert metadata.allowed_models == @models
    assert {:ok, 1} = Provider.maximum_cost(:canonical_generation, input())

    assert {:ok, 1} =
             Provider.maximum_cost(:translation, %{"canonical" => bundle(), "locale" => "nl"})

    assert {:error, :unsupported_operation} = Provider.maximum_cost(:other, %{})

    hash = metadata.config_hash

    Application.put_env(
      :brussels_wtf,
      Provider,
      Keyword.put(Application.fetch_env!(:brussels_wtf, Provider), :api_key, "rotated-secret")
    )

    assert Provider.metadata().config_hash == hash
    refute inspect(metadata) =~ "secret"
  end

  test "ProviderCredit skips when OpenAICompatibleCoverage is active" do
    assert :skipped = BrusselsWtf.ProviderCredit.check("scheduled")
  end

  test "single-batch FR generation sends only standard OpenAI payload fields and settles at 0 cost" do
    parent = self()
    standard_keys = MapSet.new(~w(model stream max_tokens temperature response_format messages))

    Req.Test.expect(Provider, fn conn ->
      {:ok, body, conn} = Plug.Conn.read_body(conn)
      decoded = Jason.decode!(body)
      send(parent, {:request, decoded})
      assert conn.request_path == "/v1/chat/completions"
      assert Plug.Conn.get_req_header(conn, "authorization") == ["Bearer secret-gateway-token"]

      if MapSet.subset?(MapSet.new(Map.keys(decoded)), standard_keys) do
        Req.Test.json(conn, response(bundle()))
      else
        conn
        |> Plug.Conn.put_status(400)
        |> Req.Test.json(%{"error" => %{"message" => "unknown field"}})
      end
    end)

    assert {:ok, output, usage} = Provider.generate_fr(input())
    assert output == bundle()

    assert Map.drop(usage, ["calls"]) == %{
             "network_calls" => 1,
             "batches" => 1,
             "model" => hd(@models),
             "input_tokens" => 120,
             "output_tokens" => 240,
             "cost_microusd" => 0,
             "cost_cents" => 0,
             "uncertain_cost_stages" => 0
           }

    assert [%{"part" => 1, "stages" => [stage]}] = usage["calls"]
    assert stage["status"] == "ok"
    assert stage["cost_known"]
    assert stage["cost_microusd"] == 0
    assert stage["response_id"] == "pi-example123"
    assert stage["provider"] == "opencode-go"

    assert_received {:request, body}
    assert body["model"] == hd(@models)
    refute Map.has_key?(body, "provider")
    refute Map.has_key?(body, "reasoning")
    refute Map.has_key?(body, "tools")
    assert body["stream"] == false
    assert body["temperature"] == 0

    assert %{"type" => "json_schema", "json_schema" => %{"strict" => true}} =
             body["response_format"]
  end

  test "HTTP 402 from an OpenAI-compatible gateway stays provider_http_error, not OpenRouter credit exhaustion" do
    BrusselsWtf.Seeds.PublicTimeline.run!()
    meeting = Council.get_ingested_meeting!("ixelles", "demo-ixelles")
    page = meeting |> Ash.load!(:meeting_page) |> Map.fetch!(:meeting_page)

    Req.Test.expect(Provider, fn conn ->
      conn |> Plug.Conn.put_status(402) |> Req.Test.json(%{"error" => %{"message" => "payment"}})
    end)

    assert {:error, {:coverage_processor_failure, %{classification: "provider_http_error"}}} =
             CoverageExecution.canonical(page, input(), Provider.metadata(), :automatic, 1)
  end

  test "retryable errors advance through ordered models while 401 stops immediately" do
    Req.Test.expect(Provider, fn conn ->
      conn |> Plug.Conn.put_status(503) |> Req.Test.json(%{"error" => %{"message" => "busy"}})
    end)

    Req.Test.expect(Provider, fn conn ->
      Req.Test.json(conn, response(bundle(), List.last(@models)))
    end)

    assert {:ok, _output, usage} = Provider.generate_fr(input())
    assert usage["model"] == List.last(@models)
    assert usage["network_calls"] == 2
    assert usage["cost_cents"] == 0

    Req.Test.expect(Provider, fn conn ->
      conn |> Plug.Conn.put_status(401) |> Req.Test.json(%{"error" => %{"message" => "nope"}})
    end)

    assert {:error, {:provider_http_error, %{http_status: 401, retryable: false}}, err_usage} =
             Provider.generate_fr(input())

    assert err_usage["network_calls"] == 1
    assert err_usage["cost_cents"] == 0
  end

  test "translation validates contract and rejects unsupported locales without network call" do
    assert {:error, :unsupported_locale, %{"network_calls" => 0, "cost_cents" => 0}} =
             Provider.translate(bundle(), "de")

    Req.Test.expect(Provider, fn conn ->
      Req.Test.json(conn, response(translated_bundle()))
    end)

    assert {:ok, translated, usage} = Provider.translate(bundle(), "en")
    assert translated == translated_bundle()
    assert usage["cost_cents"] == 0
    assert usage["network_calls"] == 1
  end

  defp input do
    %{
      "commune_slug" => "ixelles",
      "meeting_identifier" => "meeting",
      "scheduled_on" => "2026-09-10",
      "items" => [
        %{
          "key" => "1",
          "item_number" => "1",
          "procedural_state" => "proposal",
          "outcome" => "unknown",
          "source_wording" => "Approximation budgétaire",
          "claims" => [
            %{
              "key" => "claim-1",
              "kind" => "proposal",
              "text" => "Approuver la proposition budgétaire.",
              "evidence" => [
                %{
                  "citation_url" => "https://www.ixelles.be/agenda.pdf",
                  "source_origin_url" => "https://www.ixelles.be/agenda.pdf",
                  "source_sha256" => String.duplicate("a", 64),
                  "retrieved_at" => "2026-09-09T10:00:00Z",
                  "excerpt" => "Approuver la proposition budgétaire.",
                  "location" => "p. 1",
                  "synthetic" => false
                }
              ]
            }
          ]
        }
      ]
    }
  end

  defp bundle do
    %{
      "meeting_identifier" => "meeting",
      "page" => %{
        "title" => "Conseil communal d'Ixelles",
        "summary" => "Un point soumis au vote.",
        "claim_refs" => ["claim-1"]
      },
      "items" => %{
        "1" => %{
          "claim_refs" => ["claim-1"],
          "variant" => %{
            "title" => "Proposition budgétaire",
            "summary" =>
              "Le conseil examine une proposition budgétaire dont l'issue reste inconnue.",
            "proposal_summary" => "Proposition d'approbation budgétaire."
          }
        }
      }
    }
  end

  defp translated_bundle do
    %{
      "meeting_identifier" => "meeting",
      "page" => %{
        "title" => "Ixelles municipal council",
        "summary" => "One votable point.",
        "claim_refs" => ["claim-1"]
      },
      "items" => %{
        "1" => %{
          "claim_refs" => ["claim-1"],
          "variant" => %{
            "title" => "Budget proposal",
            "summary" => "The council reviews a budget proposal with an unknown outcome.",
            "proposal_summary" => "Proposal to approve the budget."
          }
        }
      }
    }
  end

  defp response(output, model \\ hd(@models)) do
    %{
      "id" => "pi-example123",
      "model" => model,
      "provider" => "opencode-go",
      "choices" => [
        %{
          "index" => 0,
          "finish_reason" => "stop",
          "message" => %{"role" => "assistant", "content" => Jason.encode!(output)}
        }
      ],
      "usage" => %{
        "prompt_tokens" => 120,
        "completion_tokens" => 240,
        "total_tokens" => 360,
        "cost" => 0
      }
    }
  end
end
