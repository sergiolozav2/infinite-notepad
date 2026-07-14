defmodule InfiniteNotepad.Notepad.UserTest do
  use InfiniteNotepad.DataCase, async: true

  alias InfiniteNotepad.Notepad.User

  test "creates an anonymous user with only an ID, IP address, and creation timestamp" do
    user =
      User
      |> Ash.Changeset.for_create(:create, %{ip_address: "2001:db8::1"})
      |> Ash.create!()

    assert is_binary(user.id)
    assert user.ip_address == "2001:db8::1"
    assert %DateTime{} = user.created_at
  end
end
