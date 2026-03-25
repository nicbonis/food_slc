defmodule FoodSlcWeb.KitchenLive do
  use FoodSlcWeb, :live_view

  # 1. Diciamo a Elixir che vogliamo usare i Filtri Avanzati di Ash!
  require Ash.Query

  # --- CERVELLO: INIZIALIZZAZIONE ---
  def mount(_params, _session, socket) do
    if connected?(socket) do
      Phoenix.PubSub.subscribe(FoodSlc.PubSub, "canale_cucina")
    end

    # Leggiamo SOLO gli ordini "pending"
    ordini_in_attesa =
      FoodSlc.Catalog.Order
      |> Ash.Query.filter(status == "pending")
      |> Ash.read!()

    {:ok, assign(socket, ordini: ordini_in_attesa)}
  end

  # --- VESTITO: GRAFICA (HTML) ---
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto py-10 min-h-screen bg-gray-50">
      <h1 class="text-5xl font-extrabold text-center text-gray-800 mb-10">
        👨‍🍳 Comande in Cucina
      </h1>

      <div class="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-6 px-4">
        <%= if @ordini == [] do %>
          <p class="text-xl text-gray-500 text-center col-span-full">Nessun ordine al momento. La cucina riposa!</p>
        <% else %>
          <%= for ordine <- @ordini do %>
            <div class="bg-white p-6 rounded-2xl shadow-lg border-l-8 border-orange-500">
              <div class="flex justify-between items-center mb-4">
                <span class="text-sm font-bold text-gray-400">
                  Ordine #<%= String.slice(ordine.id, 0..7) %>
                </span>

                <span class="bg-yellow-100 text-yellow-800 text-xs font-bold px-3 py-1 rounded-full uppercase tracking-wider">
                  <%= ordine.status %>
                </span>
              </div>

              <p class="text-3xl font-black text-gray-800 mt-4">
                € <%= :erlang.float_to_binary(ordine.total_amount / 100, decimals: 2) %>
              </p>

              <div class="mt-4 pt-4 border-t-2 border-gray-100">
                <h3 class="text-sm font-bold text-gray-500 uppercase tracking-wider mb-2">Da preparare:</h3>
                <ul class="space-y-2">
                  <%= for panino <- ordine.panini || [] do %>
                    <li class="flex items-center text-gray-800 text-lg">
                      <span class="bg-orange-100 text-orange-800 px-2 py-1 rounded text-sm font-black mr-3">
                        <%= panino["quantita"] %>x
                      </span>
                      <span class="font-bold"><%= panino["nome"] %></span>
                    </li>
                  <% end %>
                </ul>
              </div>

              <%= if ordine.status == "pending" do %>
                <button
                  phx-click="pronto"
                  phx-value-id={ordine.id}
                  class="w-full mt-6 py-3 bg-green-500 hover:bg-green-600 text-white font-bold rounded-lg shadow-md transition-colors">
                  ✔ Segna come Pronto
                </button>
              <% else %>
                <div class="w-full mt-6 py-3 bg-gray-100 text-green-600 text-center font-bold rounded-lg">
                  🎉 Pronto e Consegnato
                </div>
              <% end %>

            </div>
          <% end %>
        <% end %>
      </div>
    </div>
    """
  end

  # --- CERVELLO: EVENTI AL CLICK E ALLA RADIO ---
  def handle_event("pronto", %{"id" => id_ordine_cliccato}, socket) do
    ordine_da_cucinare = FoodSlc.Catalog.Order |> Ash.get!(id_ordine_cliccato)

    Ash.Changeset.for_update(ordine_da_cucinare, :completa)
    |> Ash.update!()

    # Rileggiamo SOLO quelli "pending" (cosi' sparisce!)
    ordini_aggiornati =
      FoodSlc.Catalog.Order
      |> Ash.Query.filter(status == "pending")
      |> Ash.read!()

    {:noreply, assign(socket, ordini: ordini_aggiornati)}
  end

  def handle_info({:nuovo_ordine}, socket) do
    # Anche quando la radio suona, prendiamo solo i "pending"
    ordini_aggiornati =
      FoodSlc.Catalog.Order
      |> Ash.Query.filter(status == "pending")
      |> Ash.read!()

    {:noreply, assign(socket, ordini: ordini_aggiornati)}
  end
end
