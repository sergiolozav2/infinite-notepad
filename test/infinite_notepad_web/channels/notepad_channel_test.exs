defmodule InfiniteNotepadWeb.NotepadChannelTest do
  use InfiniteNotepad.DataCase

  import Phoenix.ChannelTest

  alias InfiniteNotepad.Notepad.Word

  @endpoint InfiniteNotepadWeb.Endpoint

  test "broadcasts newly created words on the global notepad topic" do
    {:ok, _reply, _socket} =
      InfiniteNotepadWeb.UserSocket
      |> socket("notepad-test", %{})
      |> subscribe_and_join(InfiniteNotepadWeb.NotepadChannel, "notepad")

    Word
    |> Ash.Changeset.for_create(:create, %{
      text: "hello from the channel",
      red: 239,
      green: 68,
      blue: 68
    })
    |> Ash.create!()

    assert_push "word_created", %{
      text: "hello from the channel",
      red: 239,
      green: 68,
      blue: 68
    }
  end
end
