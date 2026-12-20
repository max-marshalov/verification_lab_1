"reset_repeat": begin
  item=new_item();
  item.bytes = '{8'h61, 8'h61};
  send_training(item);
  item=new_item();
  item.software_reset=1;
  item.bytes = '{8'h62, 8'h62};
  send_training(item);
end
