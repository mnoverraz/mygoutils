package export

import (
	"encoding/csv"
	"io"
)

type CSVExporter[T any] struct {
	Mapper Mapper[T]
}

func (e CSVExporter[T]) Export(
	items []T,
	writer io.Writer,
) error {

	_, err := writer.Write([]byte("\xEF\xBB\xBF"))
	if err != nil {
		return err
	}

	csvWriter := csv.NewWriter(writer)
	csvWriter.Comma = ';'
	defer csvWriter.Flush()

	if err := csvWriter.Write(e.Mapper.Headers()); err != nil {
		return err
	}

	for _, item := range items {

		row := e.Mapper.Map(item)

		if err := csvWriter.Write(row.Values); err != nil {
			return err
		}
	}

	return csvWriter.Error()
}
