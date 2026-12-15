package anchor_generics

// GetGenericAccount returns the GenericAccount stored under key as JSON, or "null" when there is none.
func GetGenericAccount(key string) string {
	v, ok := genericAccounts.Get(key)
	if !ok {
		return "null"
	}
	return v.(*GenericAccount).json()
}

func (a *GenericAccount) json() string {
	s := "{"
	return s + "}"
}
