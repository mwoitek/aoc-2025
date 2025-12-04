args = argv ();
diagram = get_diagram (args{1});

function accessible = accessible_rolls (diagram, max_neighbors = 4)
  accessible = 0;
  diagram_dim = rows (diagram) - 2;
  for i = 1:diagram_dim
    for j = 1:diagram_dim
      neighborhood = diagram(i:i+2,j:j+2);
      if (neighborhood(2,2) == 0) continue; endif
      if (sum (neighborhood(:)) - 1 < max_neighbors) accessible++; endif
    endfor
  endfor
endfunction

accessible = accessible_rolls (diagram);
printf ("Accessible rolls: %d\n", accessible)
