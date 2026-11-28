defmodule BrusselsWtf.Processors.CoverageRuntime do
  @moduledoc "Explicit coverage provider selection with credential-free recorded defaults."

  alias BrusselsWtf.Council.GenerationControl
  alias BrusselsWtf.Processors.{OpenAICompatibleCoverage, OpenRouterCoverage}

  def load(get_env \\ &System.get_env/1) do
    generation = GenerationControl.runtime_config(get_env)

    case get_env.("COVERAGE_PROCESSOR") do
      value when value in [nil, "", "recorded"] ->
        if generation.mode == :paid do
          raise ArgumentError,
                "paid coverage requires openrouter or openai_compatible as COVERAGE_PROCESSOR"
        end

        %{
          processor: BrusselsWtf.Processors.RecordedCorpusCoverage,
          generation: generation,
          provider_config: []
        }

      "openrouter" ->
        unless generation.mode in [:paid, :disabled] do
          raise ArgumentError, "OpenRouter requires paid or disabled coverage generation mode"
        end

        key = get_env.("OPENROUTER_API_KEY")

        if generation.mode == :paid and not valid_secret?(key) do
          raise ArgumentError, "OPENROUTER_API_KEY is required for OpenRouter coverage"
        end

        %{
          processor: OpenRouterCoverage,
          generation: generation,
          provider_config: if(generation.mode == :paid, do: [api_key: key], else: [])
        }

      "openai_compatible" ->
        unless generation.mode in [:paid, :disabled] do
          raise ArgumentError,
                "OpenAI-compatible coverage requires paid or disabled coverage generation mode"
        end

        provider_config =
          if generation.mode == :paid do
            url = parse_endpoint_url!(get_env.("COVERAGE_ENDPOINT_URL"))
            key = get_env.("COVERAGE_API_KEY")

            unless valid_secret?(key) do
              raise ArgumentError,
                    "COVERAGE_API_KEY is required for OpenAI-compatible coverage"
            end

            models = parse_models!(get_env.("COVERAGE_MODELS"))

            concurrency =
              parse_range!(get_env.("COVERAGE_CONCURRENCY"), "COVERAGE_CONCURRENCY", 1..4, 2)

            timeout_ms =
              parse_range!(
                get_env.("COVERAGE_TIMEOUT_MS"),
                "COVERAGE_TIMEOUT_MS",
                5_000..600_000,
                120_000
              )

            [
              endpoint_url: url,
              api_key: key,
              models: models,
              concurrency: concurrency,
              timeout_ms: timeout_ms
            ]
          else
            []
          end

        %{
          processor: OpenAICompatibleCoverage,
          generation: generation,
          provider_config: provider_config
        }

      _ ->
        raise ArgumentError,
              "COVERAGE_PROCESSOR must be recorded, openrouter, or openai_compatible"
    end
  end

  defp valid_secret?(key) do
    is_binary(key) and String.trim(key) == key and byte_size(key) in 1..512 and
      not String.contains?(key, ["\n", "\r", "op://"])
  end

  defp parse_endpoint_url!(value) do
    with true <- is_binary(value) and String.trim(value) == value and byte_size(value) in 1..512,
         false <- String.contains?(value, ["\n", "\r", " ", "\t"]),
         %URI{scheme: scheme, host: host, userinfo: nil} <- URI.parse(value),
         true <- scheme in ["http", "https"] and is_binary(host) and host != "" do
      value
    else
      _ ->
        raise ArgumentError,
              "COVERAGE_ENDPOINT_URL must be a valid http(s) URL without credentials"
    end
  end

  defp parse_models!(value) when value in [nil, ""], do: OpenAICompatibleCoverage.default_models()

  defp parse_models!(value) when is_binary(value) do
    models =
      value
      |> String.split(",", trim: true)
      |> Enum.map(&String.trim/1)
      |> Enum.reject(&(&1 == ""))
      |> Enum.uniq()

    if length(models) in 1..5 and
         Enum.all?(models, fn m ->
           byte_size(m) in 1..128 and Regex.match?(~r/\A[A-Za-z0-9._:\/-]+\z/, m)
         end) do
      models
    else
      raise ArgumentError,
            "COVERAGE_MODELS must list 1 to 5 valid model identifiers"
    end
  end

  defp parse_models!(_),
    do: raise(ArgumentError, "COVERAGE_MODELS must list 1 to 5 valid model identifiers")

  defp parse_range!(value, _name, _range, default) when value in [nil, ""], do: default

  defp parse_range!(value, name, range, _default) when is_binary(value) do
    case Integer.parse(value) do
      {n, ""} ->
        if n in range do
          n
        else
          raise ArgumentError, "#{name} must be an integer in #{range.first}..#{range.last}"
        end

      _ ->
        raise ArgumentError, "#{name} must be an integer in #{range.first}..#{range.last}"
    end
  end

  defp parse_range!(_value, name, range, _default) do
    raise ArgumentError, "#{name} must be an integer in #{range.first}..#{range.last}"
  end
end
