args = argv ();
diagram = get_diagram (args{1});

function accessible = accessible_rolls (diagram, max_neighbors = 4)
  accessible = 0;
  diagram_dim = rows (diagram) - 2;
  for i = 1:diagram_dim
    for j = 1:diagram_dim
      if (diagram(i+1,j+1) == 0) continue; endif
      neighborhood = diagram(i:i+2,j:j+2);
      if (sum (neighborhood(:)) <= max_neighbors) accessible++; endif
    endfor
  endfor
endfunction

accessible = accessible_rolls (diagram);
printf ("Accessible rolls: %d\n", accessible)
