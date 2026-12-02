import "flow-ld/flow-ld-jq" as fl;
{length: (fl::named_input("big") | length), bound: ($ARGS.named | has("big"))}
