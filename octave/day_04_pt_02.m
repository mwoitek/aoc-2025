args = argv ();
diagram = get_diagram (args{1});

function [diagram, removed] = remove_rolls (diagram, max_neighbors = 4)
  diagram_dim = rows (diagram) - 2;
  mask = zeros (diagram_dim);
  for i = 1:diagram_dim
    for j = 1:diagram_dim
      if (diagram(i+1,j+1) == 0) continue; endif
      neighborhood = diagram(i:i+2,j:j+2);
      if (sum (neighborhood(:)) <= max_neighbors) mask(i,j) = 1; endif
    endfor
  endfor
  diagram(2:end-1,2:end-1) = xor (diagram(2:end-1,2:end-1), mask);
  removed = sum (mask(:));
endfunction

function total = remove_all_rolls (diagram, max_neighbors = 4)
  total = 0;
  do
    [diagram, removed] = remove_rolls (diagram, max_neighbors);
    total += removed;
  until (removed == 0)
endfunction

total = remove_all_rolls (diagram);
printf ("Removed %d rolls in total\n", total)
