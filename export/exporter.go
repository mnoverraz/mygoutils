package export

import "io"

type Exporter[T any] interface {
	Export(items []T, writer io.Writer) error
}

func NewExporter[T any](format string, mapper Mapper[T]) Exporter[T] {

	switch format {

	case "csv":
		return CSVExporter[T]{
			Mapper: mapper,
		}

	case "xlsx":
		return ExcelExporter[T]{
			Mapper: mapper,
		}

	default:
		panic("unsupported format")
	}
}
