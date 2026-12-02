import "flow-ld/flow-ld-jq" as fl;
[fl::resolve_file("./x.csv"), ("../data/y" | fl::resolve_file), fl::resolve_file("/etc/../tmp/q")]
