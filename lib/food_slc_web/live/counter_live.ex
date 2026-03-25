defmodule FoodSlcWeb.CounterLive do
  use FoodSlcWeb, :live_view

  # 1. MOUNT: Cosa succede quando l'utente apre la pagina?
  # Impostiamo il nostro contatore a 0.
  def mount(_params, _session, socket) do
    {:ok, assign(socket, count: 0)}
  end

  # 2. RENDER: L'aspetto visivo (HTML + Tailwind)
  # Usiamo <%= @count %> per stampare il valore del contatore.
  # Usiamo phx-click per dire "quando clicchi, invia questo messaggio al server".
  def render(assigns) do
    ~H"""
    <div class="flex flex-col items-center justify-center min-h-screen bg-gray-50">
      <h1 class="text-4xl font-bold mb-4">Il mio primo Contatore LiveView</h1>

      <p class="text-9xl text-blue-600 font-black mb-8">
        <%= @count %>
      </p>

      <div class="space-x-4">
        <button phx-click="decrementa" class="px-6 py-3 bg-red-500 text-white rounded-lg text-2xl font-bold hover:bg-red-600">
          - 1
        </button>
        <button phx-click="incrementa" class="px-6 py-3 bg-green-500 text-white rounded-lg text-2xl font-bold hover:bg-green-600">
          + 1
        </button>
      </div>
    </div>
    """
  end

  # 3. EVENTI: Cosa succede quando il server riceve il click?
  def handle_event("incrementa", _value, socket) do
    nuovo_valore = socket.assigns.count + 1
    {:noreply, assign(socket, count: nuovo_valore)}
  end

  def handle_event("decrementa", _value, socket) do
    nuovo_valore = socket.assigns.count - 1
    {:noreply, assign(socket, count: nuovo_valore)}
  end
end
