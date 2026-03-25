defmodule FoodSlc.Catalog do
  use Ash.Domain

  resources do
    resource FoodSlc.Catalog.Product
    resource FoodSlc.Catalog.Order
  end
end
