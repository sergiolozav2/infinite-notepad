defmodule InfiniteNotepadWeb.PageControllerTest do
  use InfiniteNotepadWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ ~s(id="global-notepad")
  end

  test "the page CSRF token authorizes AshTypescript RPC requests", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    [_, csrf_token] = Regex.run(~r/<meta name="csrf-token" content="([^"]+)"/, html)

    conn =
      conn
      |> recycle()
      |> put_req_header("x-csrf-token", csrf_token)
      |> post(~p"/rpc/run", %{
        "action" => "list_words",
        "fields" => ["id", "text", "red", "green", "blue", "userId", "createdAt"]
      })

    assert %{"success" => true, "data" => data} = json_response(conn, 200)
    assert is_list(data)
  end
end
