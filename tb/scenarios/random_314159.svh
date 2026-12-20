"random_314159": begin
  int unsigned value;
  item=new_item();
  repeat (73) begin
    value=next_random();
    item.bytes.push_back((value & 3) != 0 ? 8'h00 : 8'((value>>16)%16));
  end
  send_training(item);
end
