defmodule MakeNif.MixProject do
  use Mix.Project

  def project do
    # Set build mode based on Mix environment
    build_mode = case Mix.env() do
      :prod -> "release"
      _ -> System.get_env("BUILD_MODE", "debug")
    end

    # Set environment variable for Makefile
    System.put_env("BUILD_MODE", build_mode)

    [
      app: :make_nif,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      compilers: [:elixir_make] ++ Mix.compilers(),
      make_targets: ["all"],
      make_clean: ["clean"],
      make_env: %{"BUILD_MODE" => build_mode}
    ]
  end

  def application do
    [
      extra_applications: [:logger]
    ]
  end

  defp deps do
    [
      {:elixir_make, "~> 0.6", runtime: false}
    ]
  end
end
