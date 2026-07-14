defmodule InfiniteNotepadWeb.PageController do
  use InfiniteNotepadWeb, :controller

  alias InfiniteNotepad.Notepad.User

  def index(conn, _params) do
    user =
      User
      |> Ash.Changeset.for_create(:create, %{ip_address: conn.assigns.request_id})
      |> Ash.create!()

    conn
    |> assign_prop(:user_id, user.id)
    |> assign(:page_title, "Infinite Notepad")
    |> render_inertia("App")
  end
end
