"table_multibeat": begin
  item=new_item();
  item.probe_kind=PROBE_TABLE;
  item.bytes='{8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,8'h60,
               8'h61,8'h61,8'h61,8'h61,8'h63,8'h63};
  item.enc_indices='{96,97,99};
  item.dec_indices='{256,257};
  send_probe(item);
end
