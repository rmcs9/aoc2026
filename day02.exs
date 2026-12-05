defmodule Day02 do 
  def travel(inst) do 
    Enum.map(inst, fn {prev, new} -> 
      cond do 
        prev === new -> 6
        prev < new -> new - prev
        prev > new -> 6 - prev + new
      end 
    end)
    |> Enum.sum
  end 

  def map_color(color) do 
    case color do 
      "r" -> 1 
      "o" -> 2
      "y" -> 3
      "g" -> 4
      "b" -> 5
      "v" -> 6
    end 
  end

  def rearrange_route(route_freq) do 
    # fetch all the r's, we can know there will at least be one
    {rs, _} = Map.pop(route_freq, 1)
    rs = List.duplicate(1, rs)

    # enumerate backwards from the "r" step to create the longest route
    route = Enum.to_list(6..2//-1)
      |> Enum.map(fn num -> 
        val = Map.get(route_freq, num, 0)
        List.duplicate(num, val)
      end)
      |> Enum.concat

    rs ++ route
  end 
end 

{:ok, input} = File.read("txt/day02.txt")

input = String.trim(input)
  |> String.codepoints
input = ["r" | input]

p1 = Enum.zip(input, tl(input))
  |> Enum.map(fn {prev, new} -> {Day02.map_color(prev), Day02.map_color(new)} end)
  |> Day02.travel

p2_route = Enum.map(input, fn c -> Day02.map_color(c) end)
  |> Enum.frequencies
  |> Day02.rearrange_route

p2 = Enum.zip(p2_route, tl(p2_route))
  |> Day02.travel

IO.puts("part 1: #{p1}")
IO.puts("part 2: #{p2}")

