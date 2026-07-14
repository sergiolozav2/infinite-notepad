defmodule InfiniteNotepad.Repo.Migrations.DeleteUsersTable do
  use Ecto.Migration

  def up do
    # First, drop the foreign key constraint from words table
    drop constraint(:words, "words_user_id_fkey")

    # Then drop the users table
    drop table(:users)
  end

  def down do
    # Recreate the users table
    create table(:users, primary_key: false) do
      add :id, :uuid, null: false, default: fragment("uuid_generate_v7()"), primary_key: true
      add :ip_address, :text, null: false
      add :created_at, :utc_datetime_usec,
        null: false,
        default: fragment("(now() AT TIME ZONE 'utc')")
    end

    # Recreate the foreign key constraint
    alter table(:words) do
      modify :user_id,
             references(:users,
               column: :id,
               name: "words_user_id_fkey",
               type: :uuid,
               prefix: "public",
               on_delete: :nilify_all
             )
    end
  end
end
