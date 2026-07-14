defmodule InfiniteNotepad.Notepad do
  @moduledoc """
  The domain for the shared notepad and its anonymous users.
  """

  use Ash.Domain,
    otp_app: :infinite_notepad,
    extensions: [AshTypescript.Rpc]

  typescript_rpc do
    resource InfiniteNotepad.Notepad.Word do
      rpc_action :list_words, :read
      rpc_action :create_word, :create
    end
  end

  resources do
    resource InfiniteNotepad.Notepad.User
    resource InfiniteNotepad.Notepad.Word
  end
end
