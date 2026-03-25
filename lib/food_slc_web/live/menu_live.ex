defmodule FoodSlcWeb.MenuLive do
  use FoodSlcWeb, :live_view

  # 1. MOUNT: Prepariamo il tavolo
  def mount(_params, _session, socket) do
    prodotti_dal_db = FoodSlc.Catalog.Product |> Ash.read!()

    # NOVITÀ: Oltre ai prodotti, creiamo una lista vuota chiamata "carrello: []"
   {:ok, assign(socket, products: prodotti_dal_db, carrello: [], totale: 0, messaggio: nil)}
  end

  # 2. RENDER: L'aspetto visivo
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto py-10 min-h-screen">
      <h1 class="text-5xl font-extrabold text-center text-orange-600 mb-10">
        Food SLC - Ordina Ora
      </h1>
      <%= if @messaggio do %>
        <div class="max-w-2xl mx-auto mb-8 bg-green-100 border-l-8 border-green-500 text-green-800 p-6 rounded-lg shadow-md text-2xl text-center font-black animate-bounce">
          <%= @messaggio %>
        </div>
      <% end %>
      <div class="flex flex-col md:flex-row gap-8 px-4">

        <div class="md:w-2/3 grid grid-cols-1 sm:grid-cols-2 gap-6">
        <%= for product <- @products do %>
            <div class="w-full max-w-sm bg-white border border-gray-200 rounded-2xl shadow-sm hover:shadow-xl transition-shadow duration-300">

              <div class="h-48 bg-gray-200 rounded-t-2xl flex items-center justify-center">
                <span class="text-5xl">🍔</span>
              </div>

              <div class="px-5 pb-5 pt-4">
                <h5 class="text-2xl font-bold tracking-tight text-gray-900 mb-4">
                  <%= product.name %>
                </h5>

                <div class="flex items-center justify-between">
                  <span class="text-3xl font-black text-gray-900">
                    € <%= :erlang.float_to_binary(product.price / 100, decimals: 2) %>
                  </span>

                  <button
                    phx-click="ordina"
                    phx-value-nome={product.name}
                    phx-value-prezzo={product.price}
                    class="text-white bg-orange-600 hover:bg-orange-700 focus:ring-4 focus:outline-none focus:ring-orange-300 font-medium rounded-lg text-sm px-5 py-2.5 text-center">
                    Aggiungi
                  </button>
                </div>
              </div>
            </div>
          <% end %>
        </div>

        <div class="md:w-1/3 bg-white p-6 rounded-2xl shadow-xl border-t-4 border-orange-500 h-fit">
          <div class="flex justify-between items-center mb-6">
            <h2 class="text-3xl font-bold text-gray-800">🛒 Il tuo Carrello</h2>
            <button
              phx-click="svuota"
              class="text-sm font-bold text-red-500 hover:text-red-700 underline">
              Svuota
            </button>
          </div>

          <%= if @carrello == [] do %>
            <p class="text-gray-500 italic">Il carrello è ancora vuoto.</p>
          <% else %>
          <ul class="space-y-4 mb-6">
              <%= for item <- @carrello do %>
                <li class="flex justify-between border-b pb-2 items-center">
                  <span class="font-semibold text-gray-800">
                    <span class="bg-orange-100 text-orange-800 px-2 py-1 rounded-full text-sm mr-2">
                      <%= item.quantita %>x
                    </span>
                    <%= item.nome %>
                  </span>

                  <span class="text-green-600 font-bold">
                    € <%= :erlang.float_to_binary((item.prezzo * item.quantita) / 100, decimals: 2) %>
                  </span>
                </li>
              <% end %>
            </ul>
          <% end %>
          <div class="mt-6 pt-4 border-t-2 border-gray-200">
            <div class="flex justify-between items-center text-2xl font-black text-gray-800">
              <span>Totale:</span>
              <span class="text-orange-600">
                € <%= :erlang.float_to_binary(@totale / 100, decimals: 2) %>
              </span>
            </div>

            <button
              phx-click="checkout"
              class="w-full mt-6 py-4 bg-green-500 text-white text-xl font-bold rounded-xl hover:bg-green-600 shadow-lg">
              Vai alla Cassa
            </button>
          </div>
        </div>

      </div>
    </div>
    """
  end

  # 3. EVENTI: Cosa succede al click?
def handle_event("ordina", %{"nome" => nome, "prezzo" => prezzo_stringa}, socket) do
    prezzo_numero = String.to_integer(prezzo_stringa)
    carrello_attuale = socket.assigns.carrello

    # 1. Controlliamo se il panino ESISTE GIÀ nel carrello usando "Enum.any?"
    esiste_gia? = Enum.any?(carrello_attuale, fn item -> item.nome == nome end)

    carrello_aggiornato =
      if esiste_gia? do
        # SE ESISTE: Usiamo "Enum.map" per scorrere tutta la lista.
        # Quando troviamo il panino giusto, aumentiamo la sua quantita di 1.
        Enum.map(carrello_attuale, fn item ->
          if item.nome == nome do
            %{item | quantita: item.quantita + 1} # Sintassi magica per aggiornare una mappa!
          else
            item # Se e' un altro panino, lo lasciamo intatto
          end
        end)
      else
        # SE NON ESISTE: Lo aggiungiamo per la prima volta con "quantita: 1"
        nuovo_elemento = %{nome: nome, prezzo: prezzo_numero, quantita: 1}
        carrello_attuale ++ [nuovo_elemento]
      end

    # 2. Il totale funziona esattamente come prima!
    vecchio_totale = socket.assigns.totale
    nuovo_totale = vecchio_totale + prezzo_numero

    # 3. Aggiorniamo la memoria
    {:noreply, assign(socket, carrello: carrello_aggiornato, totale: nuovo_totale)}
  end

  def handle_event("svuota", _params, socket) do
  {:noreply, assign(socket, carrello: [], totale: 0)}
  end


  def handle_event("checkout", _params, socket) do
    # ECCO LA RIGA CHE SI ERA PERSA! Leggiamo il totale dalla memoria:
    totale_da_pagare = socket.assigns.totale

    if totale_da_pagare > 0 do
      # UN SOLO SALVATAGGIO: Passiamo sia il totale che la lista dei panini
      FoodSlc.Catalog.Order
      |> Ash.Changeset.for_create(:create, %{
        total_amount: totale_da_pagare,
        panini: socket.assigns.carrello
      })
      |> Ash.create!()

      # Il microfono per avvisare la cucina
      Phoenix.PubSub.broadcast(FoodSlc.PubSub, "canale_cucina", {:nuovo_ordine})

      # Svuotiamo il carrello e mostriamo il banner
      {:noreply, assign(socket, carrello: [], totale: 0, messaggio: "🎉 Ordine inviato in cucina con successo!")}

    else
      # Errore se il carrello è vuoto
      {:noreply, assign(socket, messaggio: "⚠️ Aggiungi prima qualcosa al carrello!")}
    end
  end
end
