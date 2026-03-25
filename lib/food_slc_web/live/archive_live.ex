defmodule FoodSlcWeb.ArchiveLive do
  use FoodSlcWeb, :live_view

  # Usiamo i filtri di Ash
  require Ash.Query

  # 1. CERVELLO: Leggiamo i dati e facciamo i conti
  def mount(_params, _session, socket) do
    # Chiediamo al database SOLO gli ordini "completati"
    ordini_completati =
      FoodSlc.Catalog.Order
      |> Ash.Query.filter(status == "completato")
      |> Ash.read!()

    # LA CALCOLATRICE (Enum.reduce):
    # Partiamo da 0, passiamo in rassegna ogni ordine e sommiamo il suo totale
    incasso_totale = Enum.reduce(ordini_completati, 0, fn ordine, totale_parziale ->
      totale_parziale + ordine.total_amount
    end)

    # Salviamo in memoria sia la lista degli ordini che il numerone dell'incasso
    {:ok, assign(socket, ordini: ordini_completati, incasso: incasso_totale)}
  end

  # 2. VESTITO: Disegniamo il Cruscotto del Capo
  def render(assigns) do
    ~H"""
    <div class="max-w-6xl mx-auto py-10 min-h-screen bg-gray-50">
      <h1 class="text-5xl font-extrabold text-center text-gray-800 mb-10">
        💼 Archivio e Incassi
      </h1>

      <div class="bg-white p-8 rounded-2xl shadow-lg mb-10 text-center border-t-8 border-green-500">
        <h2 class="text-2xl font-bold text-gray-500 uppercase tracking-widest mb-2">Incasso Totale</h2>
        <p class="text-6xl font-black text-green-600">
          € <%= :erlang.float_to_binary(@incasso / 100, decimals: 2) %>
        </p>
      </div>

      <div class="bg-white rounded-2xl shadow-lg overflow-hidden">
        <table class="w-full text-left border-collapse">
          <thead>
            <tr class="bg-gray-800 text-white uppercase text-sm tracking-wider">
              <th class="p-5">ID Ordine</th>
              <th class="p-5">Stato</th>
              <th class="p-5">Cosa hanno mangiato</th>
              <th class="p-5 text-right">Totale</th>
            </tr>
          </thead>
          <tbody class="divide-y divide-gray-200">
            <%= if @ordini == [] do %>
              <tr>
                <td colspan="4" class="p-10 text-center text-gray-500 text-xl">Nessun incasso registrato al momento.</td>
              </tr>
            <% else %>
              <%= for ordine <- @ordini do %>
                <tr class="hover:bg-gray-50 transition-colors">
                  <td class="p-5 font-mono text-sm text-gray-500">
                    #<%= String.slice(ordine.id, 0..7) %>
                  </td>

                  <td class="p-5">
                    <span class="bg-green-100 text-green-800 text-xs font-bold px-3 py-1 rounded-full uppercase">
                      <%= ordine.status %>
                    </span>
                  </td>

                  <td class="p-5">
                    <ul class="text-sm text-gray-600 font-medium">
                      <%= for panino <- ordine.panini || [] do %>
                        <li><%= panino["quantita"] %>x <%= panino["nome"] %></li>
                      <% end %>
                    </ul>
                  </td>

                  <td class="p-5 text-right font-black text-lg text-gray-800">
                    € <%= :erlang.float_to_binary(ordine.total_amount / 100, decimals: 2) %>
                  </td>
                </tr>
              <% end %>
            <% end %>
          </tbody>
        </table>
      </div>

    </div>
    """
  end
end
