defmodule InfiniteNotepad.Notepad.WordTest do
  use InfiniteNotepad.DataCase, async: true

  alias InfiniteNotepad.Notepad.User
  alias InfiniteNotepad.Notepad.Word

  test "stores text longer than 200 characters with an optional user" do
    user = create_user()
    text = String.duplicate("notepad ", 30)

    word =
      Word
      |> Ash.Changeset.for_create(:create, %{
        text: text,
        red: 12,
        green: 128,
        blue: 255,
        user_id: user.id
      })
      |> Ash.create!()

    assert String.length(word.text) > 200
    assert word.user_id == user.id
    assert {word.red, word.green, word.blue} == {12, 128, 255}
    assert %DateTime{} = word.created_at
  end

  test "allows a word without a user" do
    word = create_word(%{user_id: nil})

    assert is_nil(word.user_id)
  end

  test "rejects RGB channels outside 0 through 255" do
    result =
      Word
      |> Ash.Changeset.for_create(:create, %{
        text: "invalid color",
        red: 256,
        green: 0,
        blue: 0
      })
      |> Ash.create()

    assert {:error, %Ash.Error.Invalid{}} = result
  end

  defp create_user do
    User
    |> Ash.Changeset.for_create(:create, %{ip_address: "127.0.0.1"})
    |> Ash.create!()
  end

  defp create_word(overrides) do
    attributes = Map.merge(%{text: "hello", red: 0, green: 0, blue: 0}, overrides)

    Word
    |> Ash.Changeset.for_create(:create, attributes)
    |> Ash.create!()
  end
end
