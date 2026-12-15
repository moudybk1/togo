package anchor_idl

import (
	"chain"
	"strconv"
)

// emitSimpleEvent emits the event "SimpleEvent".
func emitSimpleEvent(fieldName uint8) {
	chain.Emit("SimpleEvent",
		"field_name", strconv.FormatUint(uint64(fieldName), 10),
	)
}
