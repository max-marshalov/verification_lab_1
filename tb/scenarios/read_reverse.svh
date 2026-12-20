"read_reverse": begin
  item=new_item();
  item.bytes = '{1, 2, 2, 3, 3, 3, 3};
  item.read_order=READ_REVERSE;
  send_training(item);
end
