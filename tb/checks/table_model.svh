class table_model;
  int freq[511], label_val[511], left_node[511], right_node[511], code_len[511];
  bit active[511], present[511];
  bit [57:0] code[511];
  int root, symbols, packet_len;
  covergroup tie_cg with function sample(int pair_kind);
    option.per_instance=1;
    pair: coverpoint pair_kind { bins leaves={0}; bins leaf_internal={1}; bins internals={2}; }
  endgroup

  function new();
    tie_cg=new;
    reset();
  endfunction

  function void reset();
    foreach (freq[i]) begin
      freq[i]=0; label_val[i]=0; active[i]=0; present[i]=0;
      left_node[i]=0; right_node[i]=0; code[i]=0; code_len[i]=0;
    end
    packet_len=0; symbols=0; root=-1;
  endfunction

  function void add_beat(bit [63:0] data, int nbytes);
    for (int i=0;i<nbytes;i++) begin
      freq[int'(data[63-i*8 -: 8])]++;
      packet_len++;
    end
  endfunction

  function bit less(int a,int b);
    if (freq[a]!=freq[b]) return freq[a]<freq[b];
    if (label_val[a]!=label_val[b]) return label_val[a]<label_val[b];
    return a<b;
  endfunction
  function bit build_tree();
    int n, a, b, next_idx, stack[$], idx;
    n=0;
    for (int i=0;i<256;i++) if (freq[i]>0) begin
      active[i]=1; present[i]=1; label_val[i]=i; n++;
    end
    symbols=n; next_idx=256;
    while (n>1) begin
      for (int i=0;i<511;i++) if (active[i])
        for (int j=i+1;j<511;j++) if (active[j] && freq[i]==freq[j])
          tie_cg.sample(int'(i>=256) + int'(j>=256));
      a=-1; b=-1;
      for (int i=0;i<511;i++) if (active[i]) begin
        if (a<0 || less(i,a)) begin b=a; a=i; end
        else if (b<0 || less(i,b)) b=i;
      end
      active[a]=0; active[b]=0;
      freq[next_idx]=freq[a]+freq[b]; label_val[next_idx]=label_val[a]+label_val[b]+256;
      left_node[next_idx]=a; right_node[next_idx]=b; present[next_idx]=1; active[next_idx]=1;
      next_idx++; n--;
    end
    root=-1;
    for (int i=0;i<511;i++) if (active[i]) root=i;
    if (root<0) return 0;
    stack.push_back(root); code[root]=0; code_len[root]=0;
    while (stack.size()>0) begin
      idx=stack.pop_back();
      if (idx>=256) begin
        a=left_node[idx]; b=right_node[idx];
        code[a]=code[idx]<<1; code[b]=(code[idx]<<1)|58'd1;
        code_len[a]=code_len[idx]+1; code_len[b]=code_len[idx]+1;
        stack.push_back(a); stack.push_back(b);
      end
    end
    if (root<256) code_len[root]=1;
    return 1;
  endfunction

  function bit [63:0] encode_word(int idx);
    return {6'(code_len[idx]),code[idx]};
  endfunction

  function bit [63:0] decode_word(int idx);
    if (idx<256) return 64'hffff0000 | 64'(idx);
    return (64'(left_node[idx])<<16) | 64'(right_node[idx]);
  endfunction
endclass
