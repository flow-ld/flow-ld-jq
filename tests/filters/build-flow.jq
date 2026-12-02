# builds a flow with the constructors; its paths are made absolute
import "flow-ld/flow-ld-jq" as fl;
fl::cascade([fl::fetch("../data/d.json"), fl::jq_ref("./get-x.jq"), fl::jq_code(". * 10")])
