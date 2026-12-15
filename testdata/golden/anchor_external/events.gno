package anchor_external

import (
	"chain"
	"strconv"
)

// emitMyEvent emits the event "MyEvent".
func emitMyEvent(value uint32) {
	chain.Emit("MyEvent",
		"value", strconv.FormatUint(uint64(value), 10),
	)
}
