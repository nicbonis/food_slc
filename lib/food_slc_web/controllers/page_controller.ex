defmodule FoodSlcWeb.PageController do
  use FoodSlcWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
