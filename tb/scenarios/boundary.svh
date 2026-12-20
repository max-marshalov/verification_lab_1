"boundary": begin
  item=new_item();
  item.bytes = '{8'h00, 8'hff};
  send_training(item);
end
