defmodule BrusselsWtf.Processors.CoverageRuntimeTest do
  use ExUnit.Case, async: true
  alias BrusselsWtf.Processors.{CoverageRuntime, OpenAICompatibleCoverage, OpenRouterCoverage}

  test "defaults preserve recorded publication without requiring a key" do
    assert %{processor: BrusselsWtf.Processors.RecordedCorpusCoverage, provider_config: []} =
             CoverageRuntime.load(fn _ -> nil end)
  end

  test "OpenRouter selection requires both a key and bounded paid mode" do
    env = %{
      "COVERAGE_PROCESSOR" => "openrouter",
      "COVERAGE_GENERATION_MODE" => "paid",
      "COVERAGE_MONTHLY_BUDGET_CENTS" => "500",
      "OPENROUTER_API_KEY" => "test-key-not-real"
    }

    assert %{
             processor: OpenRouterCoverage,
             generation: %{mode: :paid, monthly_budget_cents: 500},
             provider_config: [api_key: "test-key-not-real"]
           } = CoverageRuntime.load(&Map.get(env, &1))

    assert_raise ArgumentError, ~r/OPENROUTER_API_KEY/, fn ->
      CoverageRuntime.load(&Map.get(Map.delete(env, "OPENROUTER_API_KEY"), &1))
    end

    assert_raise ArgumentError, ~r/paid or disabled/, fn ->
      CoverageRuntime.load(
        &Map.get(
          Map.put(env, "COVERAGE_GENERATION_MODE", "recorded")
          |> Map.delete("COVERAGE_MONTHLY_BUDGET_CENTS"),
          &1
        )
      )
    end
  end

  test "OpenAI-compatible selection validates endpoint URL, API key, models, and limits" do
    env = %{
      "COVERAGE_PROCESSOR" => "openai_compatible",
      "COVERAGE_GENERATION_MODE" => "paid",
      "COVERAGE_ENDPOINT_URL" => "https://gateway.example.test:8467/v1/chat/completions",
      "COVERAGE_API_KEY" => "test-gateway-token",
      "COVERAGE_MODELS" => "opencode-go/deepseek-v4.1-flash, codex-lb/gpt-6-astra",
      "COVERAGE_CONCURRENCY" => "3",
      "COVERAGE_TIMEOUT_MS" => "90000"
    }

    assert %{
             processor: OpenAICompatibleCoverage,
             generation: %{mode: :paid, monthly_budget_cents: nil},
             provider_config: [
               endpoint_url: "https://gateway.example.test:8467/v1/chat/completions",
               api_key: "test-gateway-token",
               models: ["opencode-go/deepseek-v4.1-flash", "codex-lb/gpt-6-astra"],
               concurrency: 3,
               timeout_ms: 90_000
             ]
           } = CoverageRuntime.load(&Map.get(env, &1))

    # Default models, concurrency, and timeout when optional vars are omitted
    minimal =
      Map.take(env, [
        "COVERAGE_PROCESSOR",
        "COVERAGE_GENERATION_MODE",
        "COVERAGE_ENDPOINT_URL",
        "COVERAGE_API_KEY"
      ])

    assert %{
             provider_config: [
               endpoint_url: "https://gateway.example.test:8467/v1/chat/completions",
               api_key: "test-gateway-token",
               models: ["opencode-go/deepseek-v4.1-flash", "opencode-go/deepseek-v4-flash"],
               concurrency: 2,
               timeout_ms: 120_000
             ]
           } = CoverageRuntime.load(&Map.get(minimal, &1))

    for bad_url <- [
          nil,
          "",
          "ftp://lab.test/v1/chat/completions",
          "https://user:pass@lab.test/v1/chat/completions",
          "not-a-url"
        ] do
      assert_raise ArgumentError, ~r/COVERAGE_ENDPOINT_URL/, fn ->
        CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_ENDPOINT_URL", bad_url), &1))
      end
    end

    assert_raise ArgumentError, ~r/COVERAGE_API_KEY/, fn ->
      CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_API_KEY", "op://Dev/x/y"), &1))
    end

    assert_raise ArgumentError, ~r/COVERAGE_MODELS/, fn ->
      CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_MODELS", "bad model!"), &1))
    end

    assert_raise ArgumentError, ~r/COVERAGE_CONCURRENCY/, fn ->
      CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_CONCURRENCY", "9"), &1))
    end

    assert_raise ArgumentError, ~r/COVERAGE_TIMEOUT_MS/, fn ->
      CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_TIMEOUT_MS", "100"), &1))
    end

    assert_raise ArgumentError, ~r/paid or disabled/, fn ->
      CoverageRuntime.load(&Map.get(Map.put(minimal, "COVERAGE_GENERATION_MODE", "recorded"), &1))
    end
  end

  test "disabled OpenAI-compatible processor preserves emergency stop without credentials" do
    env = %{
      "COVERAGE_PROCESSOR" => "openai_compatible",
      "COVERAGE_GENERATION_MODE" => "disabled"
    }

    assert %{
             processor: OpenAICompatibleCoverage,
             generation: %{mode: :disabled},
             provider_config: []
           } =
             CoverageRuntime.load(&Map.get(env, &1))
  end

  test "malformed or unresolved keys fail without echoing the value" do
    for key <- [
          "",
          " padded ",
          "line\nbreak",
          "op://Dev/openrouter/key",
          String.duplicate("a", 513)
        ] do
      env = %{
        "COVERAGE_PROCESSOR" => "openrouter",
        "COVERAGE_GENERATION_MODE" => "paid",
        "COVERAGE_MONTHLY_BUDGET_CENTS" => "100",
        "OPENROUTER_API_KEY" => key
      }

      assert_raise ArgumentError, "OPENROUTER_API_KEY is required for OpenRouter coverage", fn ->
        CoverageRuntime.load(&Map.get(env, &1))
      end
    end
  end

  test "disabled OpenRouter preserves emergency stop without a credential" do
    env = %{"COVERAGE_PROCESSOR" => "openrouter", "COVERAGE_GENERATION_MODE" => "disabled"}

    assert %{generation: %{mode: :disabled}, provider_config: []} =
             CoverageRuntime.load(&Map.get(env, &1))
  end

  test "unknown processor and paid recorded processor fail without echoing values" do
    assert_raise ArgumentError,
                 "COVERAGE_PROCESSOR must be recorded, openrouter, or openai_compatible",
                 fn ->
                   CoverageRuntime.load(fn
                     "COVERAGE_PROCESSOR" -> "secret-like-value"
                     _ -> nil
                   end)
                 end

    env = %{"COVERAGE_GENERATION_MODE" => "paid", "COVERAGE_MONTHLY_BUDGET_CENTS" => "500"}

    assert_raise ArgumentError, ~r/requires openrouter or openai_compatible/, fn ->
      CoverageRuntime.load(&Map.get(env, &1))
    end
  end
end
