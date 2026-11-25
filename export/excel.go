package export

import (
	"io"

	"github.com/xuri/excelize/v2"
)

type ExcelExporter[T any] struct {
	Mapper Mapper[T]
}

func (e ExcelExporter[T]) Export(items []T, writer io.Writer) error {

	f := excelize.NewFile()

	sheet := f.GetSheetName(0)

	headers := e.Mapper.Headers()

	for col, value := range headers {

		cell, err := excelize.CoordinatesToCellName(col+1, 1)
		if err != nil {
			return err
		}

		f.SetCellValue(sheet, cell, value)
	}

	for rowIndex, item := range items {

		row := e.Mapper.Map(item)

		for colIndex, value := range row.Values {

			cell, err := excelize.CoordinatesToCellName(
				colIndex+1,
				rowIndex+2,
			)
			if err != nil {
				return err
			}

			f.SetCellValue(sheet, cell, value)
		}
	}

	return f.Write(writer)
}
