defmodule FoodSlc.Catalog.Product do
  use Ash.Resource,
    domain: FoodSlc.Catalog,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "products"
    repo FoodSlc.Repo
  end

actions do
    defaults [:read, :update, :destroy]

    create :create do
      accept [:name, :price]
    end
  end

  attributes do
    uuid_primary_key :id
    attribute :name, :string, allow_nil?: false, public?: true
    attribute :price, :integer, allow_nil?: false, public?: true
  end
end
