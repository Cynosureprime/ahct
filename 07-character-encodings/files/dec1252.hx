for n = 0 to 0xFFFF {
  c = uchr(n);
  if c {
    r = convert(c, "utf8", "cp1252");
    rm = roundtrip(c, "utf8", "cp1252");
    k = "U+" . hex(chr(n, 2, "be")) . " " . hex(r) . " -> ";
    for cs in charsets("cp1252@*") {
      if encodes(c, "utf8", cs) {
        v = convert(c, "utf8", cs);
        if roundtrip(c, "utf8", cs) {
          if v != r { emit(k . hex(v), cs) }
        } else {
          if rm { emit(k . "no exact mapping, writes " . hex(v), cs) }
        }
      } else {
        if rm { emit(k . "refused", cs) }
      }
    }
  }
}
