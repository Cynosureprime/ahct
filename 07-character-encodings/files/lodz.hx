for cs in charsets("cp1252@*") { emit(convert(pass, "utf8", cs), cs) };
emit(convert(pass, "utf8", "cp1252", "bestfit"), "bestfit");
o = "";
for i = 0 to sub(ulength(pass), 1) { o = o . convert(ucut(pass, i, 1), "utf8", "cp1252", "fail") };
emit(o, "discard")
