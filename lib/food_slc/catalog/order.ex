defmodule FoodSlc.Catalog.Order do
  use Ash.Resource,
    domain: FoodSlc.Catalog,
    data_layer: AshPostgres.DataLayer

  postgres do
    table "orders"
    repo FoodSlc.Repo
  end

  actions do
    defaults [:read, :destroy]

    create :create do
      # Accettiamo il totale e la lista dei panini!
      accept [:total_amount, :panini]
    end

    update :completa do
      # L'azione del cuoco per completare l'ordine
      change set_attribute(:status, "completato")
    end
  end

  attributes do
    uuid_primary_key :id

    attribute :total_amount, :integer do
      allow_nil? false
      public? true
    end

    attribute :status, :string do
      default "pending"
      allow_nil? false
    end

    # La nostra nuova lista della spesa per il cuoco
    attribute :panini, {:array, :map} do
      default []
      public? true
    end
  end
end
