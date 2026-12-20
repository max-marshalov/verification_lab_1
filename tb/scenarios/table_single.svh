"table_single": begin
  item=new_item();
  item.probe_kind=PROBE_TABLE;
  item.bytes='{8'h61};
  item.enc_indices='{97};
  item.dec_indices='{97};
  send_probe(item);
end
