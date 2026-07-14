defmodule InfiniteNotepad.Config do
  @moduledoc """
  Loads and validates runtime configuration from dotenv and system variables.

  Values exported by the shell take precedence over values in `.env`.
  """

  import Dotenvy

  @type environment :: :dev | :test | :prod

  @spec load!(environment(), Path.t()) :: map()
  def load!(environment, root) when environment in [:dev, :test, :prod] do
    source!([
      Path.join(root, ".env"),
      System.get_env()
    ])

    %{
      start_server: env!("PHX_SERVER", :boolean, false),
      port: env!("PORT", :integer, 4000),
      repo: repo_options(environment)
    }
    |> Map.merge(environment_options(environment))
  end

  defp repo_options(:prod) do
    [
      url: env!("DATABASE_URL", :string!),
      pool_size: env!("POOL_SIZE", :integer, 10),
      socket_options: if(env!("ECTO_IPV6", :boolean, false), do: [:inet6], else: [])
    ]
  end

  defp repo_options(environment) when environment in [:dev, :test] do
    database =
      case environment do
        :dev -> env!("POSTGRES_DB", :string!, "infinite_notepad_dev")
        :test -> test_database()
      end

    [
      username: env!("POSTGRES_USER", :string!, "infinite_notepad"),
      password: env!("POSTGRES_PASSWORD", :string!, "infinite_notepad"),
      hostname: env!("POSTGRES_HOST", :string!, "localhost"),
      port: env!("POSTGRES_PORT", :integer, 5433),
      database: database,
      pool_size: env!("POSTGRES_POOL_SIZE", :integer, 10)
    ]
  end

  defp test_database do
    env!("POSTGRES_TEST_DB", :string!, "infinite_notepad_test") <>
      env!("MIX_TEST_PARTITION", :string, "")
  end

  defp environment_options(:prod) do
    %{
      dns_cluster_query: optional_string("DNS_CLUSTER_QUERY"),
      host: env!("PHX_HOST", :string!, "example.com"),
      secret_key_base: env!("SECRET_KEY_BASE", :string!)
    }
  end

  defp environment_options(_environment) do
    %{dns_cluster_query: nil, host: nil, secret_key_base: nil}
  end

  defp optional_string(name) do
    case env!(name, :string, nil) do
      "" -> nil
      value -> value
    end
  end
end
