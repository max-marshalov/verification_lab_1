"input_late": begin
  item=new_item();
  fill_pattern(item,16,4);
  item.extra_input_cycles=5;
  send_training(item);
end
