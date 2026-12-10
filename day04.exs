defmodule Day04 do 
  def process_barcodes([barcode | barcodes], instructions) do 
    instructions = process_barcode(barcode) + instructions
    process_barcodes(barcodes, instructions)
  end 

  def process_barcodes([], instructions) do 
    instructions
  end 

  def process_barcode(barcode) do 
    unique_colors = String.codepoints(barcode) 
      |> Enum.filter(fn c -> c !== "?" end) 
      |> Enum.uniq
      |> length
    # if there is only one unique color, then we already know the answer
    # else, we can start trying patterns at size(# of unique colors)
    if unique_colors <= 1, do: 1, else: find_instruction_length(barcode, unique_colors)
  end

  def find_instruction_length(barcode, in_len) do 
    # map each color in the barcode to its position in the proposed pattern
    pattern = String.codepoints(barcode)
      |> Enum.with_index
      |> Enum.map(fn {c, ind} -> {c, rem(ind, in_len)} end)
      |> Enum.group_by(&elem(&1, 1))
      |> Enum.map(fn {_, colors} -> 
        Enum.map(colors, fn {c, _} -> c end) 
        |> Enum.filter(fn c -> c !== "?" end)
      end) 

    # are there any positions in our proposed pattern, where 2 unique colors collide
    pattern_not_match = Enum.any?(pattern, fn colors -> Enum.uniq(colors) |> length > 1 end)

    #if the pattern has collisions, try again with a larger pattern
    if pattern_not_match, do: find_instruction_length(barcode, in_len + 1), else: in_len   
  end 
end 

input = File.read!("txt/day04.txt")

input1 = input |> String.split("\n", trim: true)
input2 = input |> String.replace("\n", "")

p1 = Day04.process_barcodes(input1, 0)
p2 = Day04.process_barcodes([input2], 0)

IO.puts("part 1: #{p1}")
IO.puts("part 2: #{p2}")
