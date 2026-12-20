"random_12345": begin
  item=new_item();
  repeat (9) item.bytes.push_back(8'(next_random()>>16));
  send_training(item);
end
