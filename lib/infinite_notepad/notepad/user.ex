defmodule InfiniteNotepad.Notepad.User do
  @moduledoc """
  An anonymous notepad user identified only by an ID and IP address.
  """

  use Ash.Resource,
    otp_app: :infinite_notepad,
    domain: InfiniteNotepad.Notepad,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "users"
    repo InfiniteNotepad.Repo
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      primary? true
      accept [:ip_address]
    end
  end

  attributes do
    uuid_v7_primary_key :id

    attribute :ip_address, :string do
      allow_nil? false
      public? true
      constraints max_length: 45, allow_empty?: false, trim?: true
    end

    create_timestamp :created_at
  end

  relationships do
    has_many :words, InfiniteNotepad.Notepad.Word do
      public? true
    end
  end
end
