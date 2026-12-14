defmodule Day05 do 
  def exec_p1(buttons) do 
    # make all possible sequences of length 3
    possible_button_combos = perm(buttons, 3)
    # execute the button press sequences
    seen_nums_set = exec_sequences(possible_button_combos, MapSet.new())
    MapSet.to_list(seen_nums_set) |> Enum.map(fn str -> String.to_integer(str) end) |> Enum.sum
  end

  def exec_sequences([seq | sequences], seen_nums_set) do 
    exec_sequences(sequences, MapSet.put(seen_nums_set, process_seq(seq, "0")))
  end
  def exec_sequences([], seen_nums_set), do: seen_nums_set

  def exec_p2(buttons) do 
    uniq_nums = bfs_thing(["0"], MapSet.new(), buttons)
    MapSet.to_list(uniq_nums) |> Enum.map(fn str -> String.to_integer(str) end) |> Enum.sum
  end

  def bfs_thing([head | queue], seen_nums_set, buttons) do 
    # get all the possible transformations for the display in the queue
    new_nums = for button <- buttons, do: process_seq([button], head)
    # remove displays we've already seen before
    new_nums = Enum.filter(new_nums, fn num -> num not in seen_nums_set end) 
    # add the ones we havent seen to the queue
    queue = queue ++ new_nums
    bfs_thing(queue, MapSet.union(MapSet.new(new_nums), seen_nums_set), buttons)
  end 
  def bfs_thing([], seen_nums_set, _buttons), do: seen_nums_set

  def process_seq([step | steps], display) do 
    # get the transformation function for this button
    {_type, step_func} = step 
    # apply it to the display string
    new_display = step_func.(display) 
    # lucky enough to not have any 5 digit displays in p1, 
    # otherwise this conditional would have to be split into a seperate p2 function
    if String.length(new_display) <= 4, do: process_seq(steps, new_display), else: process_seq(steps, display)
  end
  def process_seq([], display), do: display 

  def perm([], _), do: [[]]
  def perm(_,  0), do: [[]]
  def perm(list, i) do
    for x <- list, y <- perm(list, i-1), do: [x|y]
  end
end

defmodule ButtonParser do 
  def parse_mult(button_str) do
    mult = String.trim(button_str, "*") |> String.to_integer
    {:multA, fn display -> String.to_integer(display) * mult |> Integer.to_string(10) end }
  end 

  def parse_div(button_str) do 
    divisor = String.trim(button_str, "/") |> String.to_integer
    {:divA, fn display -> String.to_integer(display) |> div(divisor) |> Integer.to_string(10) end }
  end 

  def parse_to(button_str) do 
    [left, right] = String.split(button_str, "->")
    {:AtoB, fn display -> String.replace(display, left, right) end}
  end

  def parse_octal(_button_str) do
    {:oct, fn display -> String.to_integer(display) |> Integer.to_string(8) end }
  end 

  def parse_bksp(_button_str) do 
    {:bksp, fn display ->
      cond do 
        String.length(display) === 1 -> "0"
        String.length(display) > 1 -> String.slice(display, 0..String.length(display) - 2)
      end
    end}
  end 

  def parse_append(button_str) do 
    {:A, fn display -> if display === "0", do: button_str, else: display <> button_str end } 
  end 

  def parse(button_str) do 
    cond do 
      String.contains?(button_str, "*") -> parse_mult(button_str)
      String.contains?(button_str, "/") -> parse_div(button_str) 
      String.contains?(button_str, "->") -> parse_to(button_str)
      String.contains?(button_str, "oct") -> parse_octal(button_str)
      String.contains?(button_str, "bksp") -> parse_bksp(button_str)
      true -> parse_append(button_str)
    end 
  end 
end 

input = File.read!("txt/day05.txt")
  |> String.split
  |> Enum.map(fn s -> String.trim(s, "[") |> String.trim("]") end)
  |> Enum.map(fn b -> ButtonParser.parse(b) end)

p1 = Day05.exec_p1(input)
p2 = Day05.exec_p2(input)

IO.puts("part 1: #{p1}")
IO.puts("part 2: #{p2}")
