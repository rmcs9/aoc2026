defmodule Day03 do 
  def find_squares_no_rotate(forest, len) do 
    {row, idx} = hd(forest)

    squares = for tree1 <- row, tree2 when tree1 < tree2 <- row do 
      find_square_no_rotate({tree1, tree2}, idx, forest, len)
    end 

    tree_count = Enum.filter(squares, fn s -> s end) 
      |> Enum.sum  

    tree_count + if length(forest) > 1, do: find_squares_no_rotate(tl(forest), len), else: 0
  end

  def find_square_no_rotate(trees, idx, forest, len) do 
    {tree1, tree2} = trees
    square_row_reachable = len - (idx + (tree2 - tree1)) > 0
    if square_row_reachable do 
      {target_square_row, _} = Enum.filter(forest, fn {_, row} -> row === idx + (tree2 - tree1) end) |> hd
      if tree1 in target_square_row and tree2 in target_square_row, do: 1
    end
  end

  def find_squares_with_rotation(forest, len) do 
    all_squares = for {row, idx} <- forest do

      get_tree_pairings = fn tree -> 
        Enum.filter(forest, fn {_, l_ind} -> l_ind > idx end) 
        |> Enum.map(fn {lst, _} -> 
          Enum.filter(lst, fn tree2 -> tree2 > tree end) 
        end)
        |> Enum.with_index(idx + 1)
      end 

      rotated_squares = for tree <- row, valid_trees <- get_tree_pairings.(tree) do 
        find_valid_rotated_squares(forest, len, {{tree, idx}, valid_trees})
      end

      List.flatten(rotated_squares) |> Enum.sum
    end 
    Enum.sum(all_squares)
  end 

  def find_valid_rotated_squares(forest, len, tree_pairs) do 
    {{tree_x, tree_y}, {valid_trees, valid_trees_y}} = tree_pairs
    for tree2 <- valid_trees do 
      {corner3, corner4} = find_corners({tree_x, tree_y}, {tree2, valid_trees_y}) 
      if check_for_tree(forest, len, corner3) && check_for_tree(forest, len, corner4), do: 1, else: 0
    end 
  end

  def find_corners(tree1, tree2) do 
    {tree1_x, tree1_y} = tree1
    {tree2_x, tree2_y} = tree2

    delta_x = tree2_x - tree1_x 
    delta_y = tree2_y - tree1_y 

    tree3_x = tree2_x - delta_y
    tree3_y = tree2_y + delta_x

    tree4_x = tree3_x  - delta_x
    tree4_y = tree3_y - delta_y
    {{tree3_x, tree3_y}, {tree4_x, tree4_y}}
  end 

  def check_for_tree(forest, len, tree) do 
    {x, y} = tree
    if y < len do 
      target_y_row = Enum.filter(forest, fn {_, ind} -> ind === y end) 
        |> Enum.map(fn {lst, _} -> lst end)
        |> List.flatten
      x in target_y_row   
    end
  end 
end

{:ok, input} = File.read("txt/day03.txt")

input = String.split(input, "\n", trim: true)
  |> Enum.map(fn line -> 
    tree_list = String.codepoints(line) |> Enum.with_index
    for {sym, ind} when sym === "#" <- tree_list, do: ind
  end)
  |> Enum.with_index

p1 = Day03.find_squares_no_rotate(input, length(input))
p2 = Day03.find_squares_with_rotation(input, length(input)) + p1

IO.puts("part 1: #{p1}")
IO.puts("part 2: #{p2}")
