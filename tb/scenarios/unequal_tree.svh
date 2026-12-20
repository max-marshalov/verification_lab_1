"unequal_tree": begin
  item=new_item();
  repeat (6) item.bytes.push_back(16);
  repeat (3) item.bytes.push_back(17);
  repeat (2) item.bytes.push_back(18);
  send_training(item);
end
