{:ok, raw_input} = File.read("txt/day01.txt")
input = String.split(raw_input, "\n", trim: true)

solve = fn l, ord -> 
  Enum.frequencies(l)
  |> Map.to_list
  |> Enum.sort_by(&(elem(&1, 1)), ord)
  |> Enum.take(3)
  |> Enum.map(fn {k, _} -> String.to_integer(k) end)
  |> Enum.product
end

IO.puts("part 1: #{solve.(input, :desc)}")
IO.puts("part 2: #{solve.(input, :asc) }")
