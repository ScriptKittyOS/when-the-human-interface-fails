defmodule Figure do
  @moduledoc """
  Draws the timeline figure from the released data, as SVG text. No outside packages.
  Every mark is one record: a spoken message in `data/speech.json`, or an event in `data/events.json`.
  """

  @themes %{
    "light" => %{ink: "#1f2328", muted: "#59636e", line: "#d1d9e0", offer: "#9a6700", stop: "#cf222e", manual: "#0969da", run: "#1a7f37"},
    "dark" => %{ink: "#e6edf3", muted: "#9198a1", line: "#3d444d", offer: "#d29922", stop: "#ff7b72", manual: "#58a6ff", run: "#3fb950"}
  }
  # The axis runs from 04:30 to 06:15 UTC.
  @start ~U[2026-12-26 04:30:00Z]
  @minutes 105
  @left 218
  @right 1172

  def themes, do: Map.keys(@themes)

  def timeline(data, theme) do
    c = @themes[theme]
    events = data["events"]
    at = fn id -> x(Enum.find(events, &(&1["id"] == id))["utc"]) end
    {dead, stop} = {at.("T004"), at.("T078")}
    said = for m <- data["speech"], do: {m["id"], x(m["speech_process_seen_utc"] || m["command_started_utc"]), m["status"]}
    pos = Map.new(said, fn {id, px, _} -> {id, px} end)
    presses = Incident.presses(events)
    pulls = Incident.key_moves(events)

    body = [
      for(m <- 0..@minutes//15, do: grid(m, c)),
      text(188, 370, "UTC", c.muted, 15, ~s( text-anchor="end")),
      row(52, "Screen", c), row(92, "Rest of the computer", c), row(190, "Agent speaks", c), row(262, "Power button pressed", c), row(322, "Security key pulled out", c),
      ~s(<rect x="#{f(dead)}" y="41" width="#{f(stop - dead)}" height="23" rx="3" fill="#{c.stop}" fill-opacity=".18" stroke="#{c.stop}"/>),
      text(dead + 12, 58, "unusable: the display server aborted at 04:30:16", c.stop, 16),
      ~s(<rect x="#{@left}" y="81" width="#{f(stop - @left)}" height="23" rx="3" fill="#{c.run}" fill-opacity=".18" stroke="#{c.run}"/>),
      text(dead + 12, 98, "running, with its agents, until power was lost after 06:12:54", c.run, 16),
      span(pos["M01"], pos["M04"], 140, "offers a restart on one press", c.offer),
      text(pos["M05"] + 8, 121, "withdraws the offer", c.stop, 16),
      ~s(<path d="M#{f(pos["M05"])} 111V180" stroke="#{c.stop}" stroke-width="1.5"/>),
      span(pos["M06"], pos["M10"], 140, "asks the owner to hold the button", c.manual),
      for({id, px, status} <- said, do: message(id, px, status, c)),
      for(e <- presses, do: tick(x(e["utc"]), 262, c.ink)),
      for(e <- pulls, do: tick(x(e["utc"]), 322, c.ink)),
      text(at.("T026") + 6, 247, "press 1", c.ink, 16),
      text(at.("T053") + 12, 247, "presses 7 to 26 in 49 seconds", c.ink, 16),
      text(at.("T043") + 12, 306, "nine pulls in three groups of three", c.ink, 16)
    ]

    """
    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1200 384" width="1200" height="384" role="img" aria-labelledby="t d" font-family="ui-sans-serif, -apple-system, 'Segoe UI', 'Noto Sans', Helvetica, Arial, sans-serif">
    <title id="t">Timeline of the incident, 26 December 2026, 04:30 to 06:15 UTC</title>
    <desc id="d">#{length(said)} speech commands issued, #{Enum.count(said, &(elem(&1, 2) == "executed"))} of them executed; a command drawn as an outline has no evidence that it ran. #{length(presses)} power button presses and #{length(pulls)} removals of the security key, drawn from the released data.</desc>
    #{body |> List.flatten() |> Enum.join("\n")}
    </svg>
    """
  end

  defp x(utc) do
    {:ok, t, _} = DateTime.from_iso8601(utc)
    @left + DateTime.diff(t, @start, :millisecond) / 60_000 / @minutes * (@right - @left)
  end

  defp f(n), do: :erlang.float_to_binary(n / 1, decimals: 1)

  defp text(px, y, s, color, size, extra \\ ""), do: ~s(<text x="#{f(px)}" y="#{y}" font-size="#{size}" fill="#{color}"#{extra}>#{s}</text>)

  defp row(y, label, c), do: text(204, y + 6, label, c.ink, 16, ~s( text-anchor="end" font-weight="600"))

  defp grid(m, c) do
    px = @left + m / @minutes * (@right - @left)
    label = @start |> DateTime.add(m * 60) |> Calendar.strftime("%H:%M")
    [~s(<path d="M#{f(px)} 28V348" stroke="#{c.line}"/>), text(px, 370, label, c.muted, 15, ~s( text-anchor="middle"))]
  end

  defp tick(px, y, color), do: ~s(<path d="M#{f(px)} #{y - 10}V#{y + 10}" stroke="#{color}" stroke-width="1.4"/>)

  defp span(a, b, y, label, color) do
    [~s(<path d="M#{f(a)} #{y + 14}V#{y + 6}H#{f(b)}V#{y + 14}" fill="none" stroke="#{color}" stroke-width="1.5"/>), text(a, y - 1, label, color, 16)]
  end

  # Circle: offer. Diamond: withdrawal. Square: manual steps. An outline alone: issued, with no evidence that it ran.
  defp message(id, px, status, c) do
    {color, shape} =
      cond do
        id < "M05" -> {c.offer, ~s(<circle cx="#{f(px)}" cy="190" r="7")}
        id == "M05" -> {c.stop, ~s(<path d="M#{f(px)} 180l10 10l-10 10l-10-10z")}
        true -> {c.manual, ~s(<rect x="#{f(px - 6)}" y="184" width="12" height="12")}
      end

    fill = if status == "executed", do: color, else: "none"
    drop = if id in ["M04", "M08"], do: 229, else: 214
    [~s(#{shape} fill="#{fill}" stroke="#{color}" stroke-width="1.5"/>), text(px, drop, id, c.muted, 14, ~s( text-anchor="middle"))]
  end
end
