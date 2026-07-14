defmodule InfiniteNotepadWeb.NotepadChannel do
  use InfiniteNotepadWeb, :channel
  use AshTypescript.TypedChannel

  typed_channel do
    topic "notepad"

    resource InfiniteNotepad.Notepad.Word do
      publish :word_created
    end
  end

  @impl true
  def join("notepad", _payload, socket), do: {:ok, socket}
end
