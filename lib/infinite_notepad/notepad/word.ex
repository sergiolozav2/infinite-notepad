defmodule InfiniteNotepad.Notepad.Word do
  @moduledoc """
  A piece of text on the global notepad.
  """

  use Ash.Resource,
    otp_app: :infinite_notepad,
    domain: InfiniteNotepad.Notepad,
    data_layer: AshPostgres.DataLayer,
    notifiers: [Ash.Notifier.PubSub],
    extensions: [AshTypescript.Resource]

  postgres do
    table "words"
    repo InfiniteNotepad.Repo

    references do
      reference :user, on_delete: :nilify, index?: true
    end

    check_constraints do
      check_constraint :red, "words_red_in_rgb_range",
        check: "red BETWEEN 0 AND 255",
        message: "must be between 0 and 255"

      check_constraint :green, "words_green_in_rgb_range",
        check: "green BETWEEN 0 AND 255",
        message: "must be between 0 and 255"

      check_constraint :blue, "words_blue_in_rgb_range",
        check: "blue BETWEEN 0 AND 255",
        message: "must be between 0 and 255"
    end
  end

  typescript do
    type_name "Word"
  end

  actions do
    defaults [:destroy]

    read :read do
      primary? true
      public? true
    end

    create :create do
      primary? true
      public? true
      accept [:text, :red, :green, :blue, :user_id]
    end

    update :update do
      primary? true
      accept [:text, :red, :green, :blue, :user_id]
    end
  end

  pub_sub do
    module InfiniteNotepadWeb.Endpoint
    prefix "notepad"

    publish :create, [],
      event: "word_created",
      public?: true,
      transform: :notepad_entry
  end

  attributes do
    uuid_v7_primary_key :id

    attribute :text, :string do
      allow_nil? false
      public? true
      constraints allow_empty?: false
    end

    attribute :red, :integer do
      allow_nil? false
      public? true
      constraints min: 0, max: 255
    end

    attribute :green, :integer do
      allow_nil? false
      public? true
      constraints min: 0, max: 255
    end

    attribute :blue, :integer do
      allow_nil? false
      public? true
      constraints min: 0, max: 255
    end

    create_timestamp :created_at do
      public? true
    end
  end

  relationships do
    belongs_to :user, InfiniteNotepad.Notepad.User do
      allow_nil? true
      public? true
    end
  end

  calculations do
    calculate :notepad_entry,
              :auto,
              expr(%{
                id: id,
                text: text,
                red: red,
                green: green,
                blue: blue,
                user_id: user_id,
                created_at: created_at
              }) do
      public? true
    end
  end
end
