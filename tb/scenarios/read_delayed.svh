"read_delayed": begin
  item=new_item();
  item.bytes = '{1, 2, 2, 3, 3, 3, 3};
  item.extra_read_cycles=7;
  send_training(item);
end
