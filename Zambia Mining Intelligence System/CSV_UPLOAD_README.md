# Production Report CSV Upload Guide

## Overview
The ZMIS (Zambia Mining Intelligence System) now supports bulk uploading of production reports via CSV files. This feature allows you to upload multiple production reports at once, saving time and effort.

## CSV File Format

### Required Columns
Your CSV file must contain the following columns in this exact order:

| Column Name | Description | Data Type | Example |
|------------|-------------|-----------|---------|
| `company_id` | ID of the mining company | Integer | 1 |
| `report_date` | Date of the production report | Date (YYYY-MM-DD) | 2024-01-15 |
| `mineral_type` | Type of mineral produced | String | Copper |
| `quantity_produced` | Quantity of mineral produced | Decimal | 1500.5 |
| `unit` | Unit of measurement | String | MT, kg, g, oz |
| `market_price` | Market price per unit | Decimal | 8500.00 |

### Optional Columns
- `notes` - Additional notes about the report (optional)

### Sample CSV File
A sample CSV file (`sample_production_reports.csv`) is included in the project directory. Here's what it looks like:

```csv
company_id,report_date,mineral_type,quantity_produced,unit,market_price
1,2024-01-15,Copper,1500.5,MT,8500.00
1,2024-01-22,Copper,1750.3,MT,8600.00
2,2024-01-15,Cobalt,500.2,MT,35000.00
2,2024-01-22,Cobalt,550.8,MT,35200.00
3,2024-01-15,Gold,25.5,kg,58000.00
3,2024-01-22,Gold,28.3,kg,58500.00
```

## How to Upload CSV

1. **Navigate to Create Report Screen**
   - Go to the "Create Production Report" screen from the main menu

2. **Prepare Your CSV File**
   - Create or update a CSV file with the required columns
   - Ensure all required fields are filled
   - Verify that `company_id` corresponds to existing companies in the system
   - Use the correct date format (YYYY-MM-DD)

3. **Upload the File**
   - Click the "Upload CSV File" button in the blue card section
   - Select your CSV file from your device
   - Wait for the upload to complete

4. **Review Results**
   - A dialog will show you the upload results:
     - Number of successfully uploaded reports
     - Number of failed reports (if any)
     - Detailed error messages for failed rows

## Automatic Calculations

The system automatically calculates the following for each report:
- **Total Value**: `quantity_produced × market_price`
- **Royalty Due**: `total_value × 6%` (6% is the standard royalty rate)

## Validation Rules

1. **Required Fields**: All columns must have values
2. **Data Types**:
   - `company_id` must be a valid integer
   - `quantity_produced` and `market_price` must be valid decimal numbers
   - `report_date` must be in YYYY-MM-DD format
3. **Company ID**: Must correspond to an existing company in the database
4. **Positive Values**: Quantity and price must be greater than 0

## Error Handling

If any row in the CSV has errors:
- The system will skip that row and continue with the next ones
- You'll see a detailed error message showing:
  - Row number with the error
  - Type of error
  - The data that caused the error
- Successfully processed rows will still be saved

## Tips for Success

1. **Use the Sample Template**: Start with `sample_production_reports.csv` and modify it
2. **Check Company IDs**: Ensure all company IDs exist in the system before uploading
3. **Date Format**: Always use YYYY-MM-DD format for dates
4. **Decimal Numbers**: Use dots (.) for decimal separators, not commas
5. **No Empty Rows**: Remove any empty rows from your CSV file
6. **UTF-8 Encoding**: Save your CSV file with UTF-8 encoding

## Backend API Endpoint

The bulk upload feature uses the following API endpoint:
```
POST /api/mining/production-reports/bulk-upload
```

Request body:
```json
{
  "csv_data": "company_id,report_date,mineral_type,quantity_produced,unit,market_price\n1,2024-01-15,Copper,1500.5,MT,8500.00"
}
```

Response:
```json
{
  "message": "Bulk upload completed",
  "success_count": 5,
  "error_count": 1,
  "errors": [
    {
      "row": 3,
      "error": "Company not found",
      "data": {...}
    }
  ]
}
```

## Supported Mineral Types

- Copper
- Cobalt
- Gold
- Emerald
- Other

## Supported Units

- MT (Metric Tons)
- kg (Kilograms)
- g (Grams)
- oz (Ounces)

## Troubleshooting

### "Invalid CSV format" error
- Check that your file has all required columns
- Ensure column names match exactly (case-sensitive)

### "Company not found" error
- Verify that the company_id exists in the system
- Check the Companies list to see available company IDs

### "Invalid data format" error
- Check that numbers are formatted correctly
- Verify date format is YYYY-MM-DD
- Remove any special characters or extra spaces

### Upload button not responding
- Ensure you have a stable internet connection
- Check that the backend server is running
- Verify your authentication token is valid

## Support

For issues or questions about CSV uploads, please contact your system administrator or refer to the main system documentation.
