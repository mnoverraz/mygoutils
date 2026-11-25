package export

type Row struct {
	Values []string
}

type Mapper[T any] interface {
	Headers() []string
	Map(item T) Row
}
