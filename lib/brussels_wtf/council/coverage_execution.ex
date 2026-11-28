defmodule BrusselsWtf.Council.CoverageExecution do
  @moduledoc "Executes one coverage processor call and records its immutable outcome."

  alias BrusselsWtf.Council
  alias BrusselsWtf.Council.PublicationInput
  alias BrusselsWtf.Processors.Coverage

  @doc """
  Runs or adopts canonical French generation.

  Options: `:reuse?` adopts the newest succeeded run of exactly this call instead of
  paying for it again, and `:generation_ref` names the generation for budget keys.
  """
  def canonical(page, input, metadata, generation_kind, retry, opts \\ []) do
    execute(
      page,
      "fr",
      :canonical_generation,
      nil,
      input,
      metadata.canonical_method,
      metadata,
      generation_kind,
      retry,
      opts,
      fn -> Coverage.generate_fr(input) end
    )
  end

  def translation(
        page,
        canonical_run,
        canonical_output,
        locale,
        metadata,
        generation_kind,
        retry,
        opts \\ []
      )
      when locale in ["nl", "en"] do
    input = %{
      "canonical_output_hash" => canonical_run.output_hash,
      "canonical" => canonical_output,
      "locale" => locale
    }

    execute(
      page,
      locale,
      :translation,
      canonical_run.id,
      input,
      metadata.translation_method,
      metadata,
      generation_kind,
      retry,
      opts,
      fn -> Coverage.translate(canonical_output, locale) end
    )
  end

  defp execute(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         method,
         metadata,
         generation_kind,
         retry,
         opts,
         fun
       ) do
    case Keyword.get(opts, :reuse?, false) &&
           reusable_run(page, operation, locale, parent_run_id, input, method, metadata) do
      %{} = run ->
        # Adopting an earlier succeeded run makes no provider call and reserves nothing:
        # its cost was already charged when it ran. Lineage stays that run's own.
        {:ok, run.output, run}

      _none ->
        execute_new(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          method,
          metadata,
          generation_kind,
          retry,
          Keyword.get(opts, :generation_ref),
          fun
        )
    end
  end

  defp reusable_run(page, operation, locale, parent_run_id, input, method, metadata) do
    case Council.find_reusable_coverage_run(%{
           meeting_page_id: page.id,
           operation: operation,
           locale: locale,
           input_hash: PublicationInput.hash(input),
           parent_run_id: parent_run_id,
           processor_name: metadata.processor_name,
           processor_version: metadata.processor_version,
           config_hash: metadata.config_hash,
           provider_category: metadata.provider_category,
           method: method
         }) do
      {:ok, %{} = run} ->
        if MapSet.new(run.carried_provenance || []) ==
             MapSet.new(carried_provenance(metadata, operation)),
           do: run

      _none ->
        nil
    end
  end

  defp execute_new(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         method,
         metadata,
         generation_kind,
         retry,
         generation_ref,
         fun
       ) do
    with :ok <- BrusselsWtf.Council.GenerationControl.before_call(metadata, generation_kind),
         {:ok, reservation} <-
           BrusselsWtf.Council.GenerationControl.reserve_call(
             page,
             operation,
             locale,
             input,
             metadata,
             retry,
             generation_ref
           ) do
      execute_permitted(
        page,
        locale,
        operation,
        parent_run_id,
        input,
        method,
        metadata,
        reservation,
        fun
      )
    else
      {:defer, reason} -> {:deferred, reason}
      {:error, reason} -> {:error, reason}
    end
  end

  defp execute_permitted(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         method,
         metadata,
         reservation,
         fun
       ) do
    started_at = System.monotonic_time()
    result = safe_invoke(fun)

    duration_ms =
      System.convert_time_unit(System.monotonic_time() - started_at, :native, :millisecond)

    case result do
      {:ok, output} when is_map(output) ->
        succeed(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          output,
          method,
          metadata,
          metadata.usage,
          reservation,
          duration_ms
        )

      {:ok, output, usage} when is_map(output) and is_map(usage) ->
        succeed(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          output,
          method,
          metadata,
          usage,
          reservation,
          duration_ms
        )

      {:error, reason} ->
        fail(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          method,
          metadata,
          metadata.usage,
          reservation,
          duration_ms,
          failure_details(reason, metadata)
        )

      {:error, reason, usage} when is_map(usage) ->
        fail(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          method,
          metadata,
          usage,
          reservation,
          duration_ms,
          failure_details(reason, metadata)
        )

      _unexpected ->
        fail(
          page,
          locale,
          operation,
          parent_run_id,
          input,
          method,
          metadata,
          metadata.usage,
          reservation,
          duration_ms,
          %{"classification" => "invalid_processor_response"}
        )
    end
  end

  defp safe_invoke(fun) do
    fun.()
  rescue
    _exception -> {:error, :processor_exception}
  catch
    :exit, _reason -> {:error, :processor_exit}
    _kind, _reason -> {:error, :processor_throw}
  end

  defp succeed(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         output,
         method,
         metadata,
         usage,
         reservation,
         duration_ms
       ) do
    run =
      record(
        page,
        locale,
        operation,
        parent_run_id,
        input,
        output,
        method,
        metadata,
        usage,
        duration_ms
      )

    case BrusselsWtf.Council.GenerationControl.reconcile_call(reservation, run, usage) do
      :ok -> {:ok, output, run}
      {:defer, reason} -> {:deferred, reason}
    end
  end

  defp fail(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         method,
         metadata,
         usage,
         reservation,
         duration_ms,
         failure_details
       ) do
    run =
      record_failure(
        page,
        locale,
        operation,
        parent_run_id,
        input,
        method,
        metadata,
        usage,
        duration_ms,
        failure_details
      )

    case BrusselsWtf.Council.GenerationControl.reconcile_call(reservation, run, usage) do
      :ok ->
        {:error,
         {:coverage_processor_failure,
          %{
            run_id: run.id,
            classification: failure_details["classification"],
            locale: locale
          }}}

      {:defer, reason} ->
        {:deferred, reason}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp record(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         output,
         method,
         metadata,
         usage,
         duration
       ) do
    Council.record_coverage_run!(%{
      meeting_page_id: page.id,
      parent_run_id: parent_run_id,
      operation: operation,
      locale: locale,
      input_hash: PublicationInput.hash(input),
      output_hash: PublicationInput.hash(output),
      processor_name: metadata.processor_name,
      processor_version: metadata.processor_version,
      config_hash: metadata.config_hash,
      provider_category: metadata.provider_category,
      model: executed_model(metadata, usage),
      method: method,
      carried_provenance: carried_provenance(metadata, operation),
      status: :succeeded,
      input: input,
      output: output,
      usage: usage,
      duration_ms: duration,
      failure_details: %{}
    })
  end

  defp record_failure(
         page,
         locale,
         operation,
         parent_run_id,
         input,
         method,
         metadata,
         usage,
         duration,
         failure_details
       ) do
    Council.record_coverage_run!(%{
      meeting_page_id: page.id,
      parent_run_id: parent_run_id,
      operation: operation,
      locale: locale,
      input_hash: PublicationInput.hash(input),
      output_hash: PublicationInput.hash(failure_details),
      processor_name: metadata.processor_name,
      processor_version: metadata.processor_version,
      config_hash: metadata.config_hash,
      provider_category: metadata.provider_category,
      model: executed_model(metadata, usage),
      method: method,
      carried_provenance: carried_provenance(metadata, operation),
      status: :failed,
      input: input,
      output: %{},
      usage: usage,
      duration_ms: duration,
      failure_details: failure_details
    })
  end

  # Only the trusted processor's explicit allowlist may replace its planned model
  # chain. Raw provider strings and other adapters' usage never supply provenance.
  defp executed_model(metadata, usage) do
    actual = Map.get(usage, "model")

    if is_binary(actual) and actual in Map.get(metadata, :allowed_models, []) do
      actual
    else
      metadata.model
    end
  end

  defp carried_provenance(metadata, :canonical_generation),
    do: Map.get(metadata, :canonical_carried_provenance, [])

  defp carried_provenance(metadata, :translation),
    do: Map.get(metadata, :translation_carried_provenance, [])

  defp failure_details(reason, metadata) do
    classification = classify_failure(reason, metadata)

    safe_details =
      case reason do
        {_kind, details} when is_map(details) ->
          details
          |> Map.take([:retryable, "retryable", :http_status, "http_status", :stage, "stage"])
          |> Map.new(fn {key, value} -> {to_string(key), safe_detail(value)} end)

        _reason ->
          %{}
      end

    Map.put(safe_details, "classification", classification)
  end

  defp safe_detail(value) when is_boolean(value) or is_integer(value), do: value
  defp safe_detail(value) when is_atom(value), do: Atom.to_string(value)
  defp safe_detail(_value), do: "redacted"

  # Out of provider credit: only OpenRouter has the balance-recovery monitor; other
  # providers keep HTTP 402 on the normal processor-failure path.
  defp classify_failure(
         {:provider_http_error, %{http_status: 402}},
         %{provider_category: "openrouter"}
       ),
       do: "provider_credit_exhausted"

  defp classify_failure(reason, _metadata) when is_atom(reason), do: Atom.to_string(reason)

  defp classify_failure({kind, _details}, _metadata) when is_atom(kind),
    do: Atom.to_string(kind)

  defp classify_failure(_reason, _metadata), do: "coverage_processor_failure"
end
