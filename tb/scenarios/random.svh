"random": begin
  item=new_item();
  repeat (37) item.bytes.push_back(8'((next_random()>>16)%8));
  send_training(item);
end
