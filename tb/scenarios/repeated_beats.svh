"repeated_beats": begin
  item=new_item();
  repeat (17) item.bytes.push_back(8'h61);
  send_training(item);
end
