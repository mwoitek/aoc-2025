function diagram = get_diagram (input_path)
  input_str = strtrim (fileread (input_path));
  input_str = strrep (input_str, ".", "0");
  input_str = strrep (input_str, "@", "1");
  input_lines = strsplit (input_str);
  diagram_dim = length (input_lines);
  diagram = zeros (diagram_dim+2);
  for i = 1:diagram_dim
    i1 = i+1;
    curr_line = input_lines{i};
    for j = 1:diagram_dim
      diagram(i1,j+1) = str2num (curr_line(j));
    endfor
  endfor
endfunction
