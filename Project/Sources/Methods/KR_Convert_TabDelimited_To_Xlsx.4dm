//%attributes = {"lang":"en"}
#DECLARE($tabDelimitedText_t : Text; $pathToSaveXlsx_t : Text; $options_ob : Object) : Object

If (False)
	KR_Convert_TabDelimited_To_Xlsx  // ($tabDelimitedText_t : Text; $pathToSaveXlsx_t : Text; $options_ob : Object) : Object
	
	// Example (the variables are the method parameters, declared by #DECLARE)
	// $tabDelimitedText_t : Text, $pathToSaveXlsx_t : Text, $options_ob : Object
	$tabDelimitedText_t:="First Name\tLast Name\tCity\tCountry"
	$tabDelimitedText_t:=$tabDelimitedText_t+"\r"+"John\tDoe\tNew York\tUSA"
	$tabDelimitedText_t:=$tabDelimitedText_t+"\r"+"Jean\tDupond\tParis\tFrance"
	$tabDelimitedText_t:=$tabDelimitedText_t+"\r"+"Juan\tGonzalez\tMadrid\tSpain"
	$pathToSaveXlsx_t:=Folder(fk desktop folder).file("my-test-file.xlsx").platformPath
	
	// All the optional parameters (the values shown are the default values)
	$options_ob:={\
		firstSheetName: "Sheet1"; \
		isFirstLineFormatted: True; \
		isCellsBordered: True; \
		numberOfTopLinesToFreeze: 1; \
		numberOfLeftColumnsToFreeze: 1; \
		isToRunWithoutAlert: False; \
		isToReplaceDocIfExists: False; \
		isToOfferToRevealInFinder: True\
		}
	$result_ob:=KR_Convert_TabDelimited_To_Xlsx($tabDelimitedText_t; $pathToSaveXlsx_t; $options_ob)
	// $result_ob.success : Boolean, $result_ob.errorMessage : Text
End if 

// $tabDelimitedText_t: tab delimited text, one line per row.
// $pathToSaveXlsx_t: path of the .xlsx file to save, including the file name. A path starting with / is a POSIX path, otherwise a system path.
// $options_ob: optional.
//   firstSheetName                : Text, name of the first sheet.
//   isFirstLineFormatted          : Boolean, format the first line as a header. Default True.
//   isCellsBordered               : Boolean, draw borders around the cells. Default True.
//   numberOfTopLinesToFreeze      : Integer, number of top lines to freeze. Default 1.
//   numberOfLeftColumnsToFreeze   : Integer, number of left columns to freeze. Default 1.
//   isToRunWithoutAlert           : Boolean, no CONFIRM and no ALERT. If the file already exists and isToReplaceDocIfExists is False, the method returns without replacing it. Also forces isToOfferToRevealInFinder to False. Default False.
//   isToReplaceDocIfExists        : Boolean, if the document already exists, replace it without asking. Default False.
//   isToOfferToRevealInFinder     : Boolean, when the document is saved, ask if the user wants to open its location. Always False when isToRunWithoutAlert is True. Default True.

// Returns $result_ob: {success : Boolean; errorMessage : Text}. Default: success False, errorMessage "".
// success is True only when the .xlsx file has been written. Otherwise errorMessage says why not.

var $result_ob : Object
var $firstSheetName_t : Text
var $isFirstLineFormatted_b; $isCellsBordered_b; $isToRunWithoutAlert_b; $isToOfferToRevealInFinder_b; $isToReplaceDocIfExists_b : Boolean
var $numberOfTopLinesToFreeze_l; $numberOfLeftColumnsToFreeze_l : Integer

$firstSheetName_t:=($options_ob=Null) ? "" : String($options_ob.firstSheetName)
$isFirstLineFormatted_b:=(($options_ob=Null) || ($options_ob.isFirstLineFormatted=Null)) ? True : Bool($options_ob.isFirstLineFormatted)
$isCellsBordered_b:=(($options_ob=Null) || ($options_ob.isCellsBordered=Null)) ? True : Bool($options_ob.isCellsBordered)
$numberOfTopLinesToFreeze_l:=(($options_ob=Null) || ($options_ob.numberOfTopLinesToFreeze=Null)) ? 1 : Num($options_ob.numberOfTopLinesToFreeze)
$numberOfLeftColumnsToFreeze_l:=(($options_ob=Null) || ($options_ob.numberOfLeftColumnsToFreeze=Null)) ? 1 : Num($options_ob.numberOfLeftColumnsToFreeze)
$result_ob:={success: False; errorMessage: ""}

$isToRunWithoutAlert_b:=(($options_ob=Null) || ($options_ob.isToRunWithoutAlert=Null)) ? False : Bool($options_ob.isToRunWithoutAlert)
$isToReplaceDocIfExists_b:=(($options_ob=Null) || ($options_ob.isToReplaceDocIfExists=Null)) ? False : Bool($options_ob.isToReplaceDocIfExists)
$isToOfferToRevealInFinder_b:=(($options_ob=Null) || ($options_ob.isToOfferToRevealInFinder=Null)) ? True : Bool($options_ob.isToOfferToRevealInFinder)
If ($isToRunWithoutAlert_b)
	$isToOfferToRevealInFinder_b:=False
End if 

If ($pathToSaveXlsx_t="")
	$result_ob.errorMessage:="No path to save the document."
	return $result_ob
End if 

// An .xlsx file is a zip of XML files: write them in a temporary folder, then zip that folder.
var $escapeXml_f : 4D.Function
var $lines_co; $rows_co; $cells_co; $rowsXml_co; $cellsXml_co; $columnLetters_co; $columnWidths_co; $parts_co : Collection
var $line_t; $cell_t; $value_t; $letters_t; $ref_t; $width_t; $sheetXml_t; $stylesXml_t; $paneXml_t; $kind_t; $activePane_t; $invalidCharacters_t : Text
var $counter_l; $counter2_l; $columnsCount_l; $style_l; $month_l; $day_l; $year_l; $index_l; $serial_l : Integer
var $width_r : Real
var $date_d : Date
var $isHeaderRow_b; $created_b : Boolean
var $destination_fi; $lock_fi : 4D.File
var $temporary_fl : 4D.Folder
var $temporaryPath_t : Text
var $zip_ob : Object

// Existing file: replace it without asking, ask before replacing it, or leave it as it is when no alert is wanted
$destination_fi:=File($pathToSaveXlsx_t; (Substring($pathToSaveXlsx_t; 1; 1)="/") ? fk posix path : fk platform path)
If ($destination_fi.exists)
	
	If ((Not($isToReplaceDocIfExists_b)) && $isToRunWithoutAlert_b)
		$result_ob.errorMessage:="The document already exists."
		return $result_ob
	End if 
	
	// Excel creates ~$name.xlsx next to a workbook while it is open
	$lock_fi:=$destination_fi.parent.file("~$"+$destination_fi.fullName)
	If ($lock_fi.exists)
		$result_ob.errorMessage:="The document is open in Excel."
		If (Not($isToRunWithoutAlert_b))
			ALERT("“"+$destination_fi.fullName+"” is open in Excel. Close it and try again.")
		End if 
		return $result_ob
	End if 
	
	If (Not($isToReplaceDocIfExists_b))
		CONFIRM("“"+$destination_fi.fullName+"” already exists. Do you want to replace it?")
		If (OK#1)
			$result_ob.errorMessage:="The user did not want to replace the existing document."
			return $result_ob
		End if 
	End if 
	
	Try
		$destination_fi.delete()
	Catch
		// the file could not be deleted, checked below
	End try
	If ($destination_fi.exists)
		$result_ob.errorMessage:="The existing document could not be replaced."
		If (Not($isToRunWithoutAlert_b))
			ALERT("“"+$destination_fi.fullName+"” could not be replaced. Close it in Excel and try again.")
		End if 
		return $result_ob
	End if 
	
End if 

$escapeXml_f:=Formula(Replace string(Replace string(Replace string(Replace string($1; "&"; "&amp;"); "<"; "&lt;"); ">"; "&gt;"); "\""; "&quot;"))

// Sheet name: no : \ / ? * [ ], no ' at the start or end, 31 characters maximum
$firstSheetName_t:=Substring($firstSheetName_t; 1; 31)
$invalidCharacters_t:=":\\/?*[]"
For ($counter_l; 1; Length($invalidCharacters_t))
	$firstSheetName_t:=Replace string($firstSheetName_t; Substring($invalidCharacters_t; $counter_l; 1); "-")
End for 
$firstSheetName_t:=Replace string($firstSheetName_t; "'"; "-")
If ($firstSheetName_t="")
	$firstSheetName_t:="Sheet1"
End if 

// Rows and cells
$tabDelimitedText_t:=Replace string(Replace string($tabDelimitedText_t; "\r\n"; "\r"); "\n"; "\r")
$lines_co:=Split string($tabDelimitedText_t; "\r")
If (($lines_co.length>0) && ($lines_co[$lines_co.length-1]=""))
	$lines_co.pop()
End if 
$rows_co:=[]
$columnsCount_l:=0
For each ($line_t; $lines_co)
	$cells_co:=Split string($line_t; "\t")
	$rows_co.push($cells_co)
	If ($cells_co.length>$columnsCount_l)
		$columnsCount_l:=$cells_co.length
	End if 
End for each 
If ($columnsCount_l=0)
	$columnsCount_l:=1
End if 

// Column letters (A, B, ... Z, AA, ...) and widths
$columnLetters_co:=[]
$columnWidths_co:=[]
// Letters up to the first scrolling column too, which can be after the last data column
For ($counter_l; 1; Choose($numberOfLeftColumnsToFreeze_l+1>$columnsCount_l; $numberOfLeftColumnsToFreeze_l+1; $columnsCount_l))
	$index_l:=$counter_l
	$letters_t:=""
	While ($index_l>0)
		$letters_t:=Char(65+(($index_l-1)%26))+$letters_t
		$index_l:=($index_l-1)\26
	End while 
	$columnLetters_co.push($letters_t)
	$columnWidths_co.push(8)
End for 

// Cells
$rowsXml_co:=[]
For ($counter_l; 1; $rows_co.length)
	
	$cells_co:=$rows_co[$counter_l-1]
	$isHeaderRow_b:=($isFirstLineFormatted_b && ($counter_l=1))
	$cellsXml_co:=[]
	
	For ($counter2_l; 1; $columnsCount_l)
		
		$cell_t:=($counter2_l<=$cells_co.length) ? $cells_co[$counter2_l-1] : ""
		If (Match regex("[\\x00-\\x08\\x0B\\x0C\\x0E-\\x1F]"; $cell_t; 1))
			For ($index_l; 1; 31)
				$cell_t:=Replace string($cell_t; Char($index_l); " ")
			End for 
		End if 
		$ref_t:=$columnLetters_co[$counter2_l-1]+String($counter_l)
		
		// Width of the column: longest word for the header, longest text for the others
		If ($isHeaderRow_b)
			$width_r:=0
			For each ($value_t; Split string($cell_t; " "))
				If (Length($value_t)>$width_r)
					$width_r:=Length($value_t)
				End if 
			End for each 
			$width_r:=($width_r*1.3)+3
		Else 
			$width_r:=(Length($cell_t)*1.1)+2
		End if 
		If ($width_r>$columnWidths_co[$counter2_l-1])
			$columnWidths_co[$counter2_l-1]:=Choose($width_r>60; 60; $width_r)
		End if 
		
		// Kind of value: 0 text, 1 integer or text number, 2 amount, 3 date
		$kind_t:="text"
		$style_l:=2
		$value_t:=$cell_t
		If ($isHeaderRow_b)
			$style_l:=1
		Else 
			Case of 
				: ($cell_t="")
				: (Match regex("^-?\\d{1,3}(,\\d{3})+(\\.\\d+)?$"; $cell_t; 1))
					$kind_t:="number"
					$style_l:=4
					$value_t:=Replace string($cell_t; ","; "")
				: (Match regex("^-?\\d+\\.\\d+$"; $cell_t; 1))
					$kind_t:="number"
					$style_l:=4
				: (Match regex("^-?([1-9]\\d{0,8}|0)$"; $cell_t; 1))
					$kind_t:="number"
					$style_l:=3
				: (Match regex("^\\d{1,2}/\\d{1,2}/(\\d{2}|\\d{4})$"; $cell_t; 1))
					$parts_co:=Split string($cell_t; "/")
					$month_l:=Num($parts_co[0])
					$day_l:=Num($parts_co[1])
					$year_l:=Num($parts_co[2])
					If ($year_l<100)
						$year_l:=$year_l+2000
					End if 
					$date_d:=Add to date(!2000-01-01!; $year_l-2000; $month_l-1; $day_l-1)
					If (($month_l>=1) && ($month_l<=12) && ($day_l>=1) && (Month of($date_d)=$month_l) && (Day of($date_d)=$day_l))
						$serial_l:=$date_d-!1899-12-30!
						$kind_t:="number"
						$style_l:=5
						$value_t:=String($serial_l)
					End if 
			End case 
		End if 
		
		Case of 
			: ($kind_t="number")
				$cellsXml_co.push("<c r=\""+$ref_t+"\" s=\""+String($style_l)+"\"><v>"+$value_t+"</v></c>")
			: ($value_t#"")
				$cellsXml_co.push("<c r=\""+$ref_t+"\" s=\""+String($style_l)+"\" t=\"inlineStr\"><is><t xml:space=\"preserve\">"+$escapeXml_f.call(Null; $value_t)+"</t></is></c>")
			: ($isCellsBordered_b)
				$cellsXml_co.push("<c r=\""+$ref_t+"\" s=\"2\"/>")
		End case 
		
	End for 
	
	$rowsXml_co.push("<row r=\""+String($counter_l)+"\">"+$cellsXml_co.join("")+"</row>")
	
End for 

// Column widths
$width_t:="<cols>"
For ($counter_l; 1; $columnsCount_l)
	$width_t:=$width_t+"<col min=\""+String($counter_l)+"\" max=\""+String($counter_l)+"\" width=\""+JSON Stringify(Round($columnWidths_co[$counter_l-1]; 2))+"\" customWidth=\"1\"/>"
End for 
$width_t:=$width_t+"</cols>"

// Frozen panes
$paneXml_t:=""
If (($numberOfTopLinesToFreeze_l>0) | ($numberOfLeftColumnsToFreeze_l>0))
	Case of 
		: (($numberOfTopLinesToFreeze_l>0) && ($numberOfLeftColumnsToFreeze_l>0))
			$activePane_t:="bottomRight"
		: ($numberOfTopLinesToFreeze_l>0)
			$activePane_t:="bottomLeft"
		Else 
			$activePane_t:="topRight"
	End case 
	$paneXml_t:="<pane"
	If ($numberOfLeftColumnsToFreeze_l>0)
		$paneXml_t:=$paneXml_t+" xSplit=\""+String($numberOfLeftColumnsToFreeze_l)+"\""
	End if 
	If ($numberOfTopLinesToFreeze_l>0)
		$paneXml_t:=$paneXml_t+" ySplit=\""+String($numberOfTopLinesToFreeze_l)+"\""
	End if 
	// First cell of the scrolling area
	$ref_t:=$columnLetters_co[$numberOfLeftColumnsToFreeze_l]+String($numberOfTopLinesToFreeze_l+1)
	$paneXml_t:=$paneXml_t+" topLeftCell=\""+$ref_t+"\" activePane=\""+$activePane_t+"\" state=\"frozen\"/>"
	$paneXml_t:=$paneXml_t+"<selection pane=\""+$activePane_t+"\"/>"
End if 

$sheetXml_t:="<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
$sheetXml_t:=$sheetXml_t+"<worksheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
$sheetXml_t:=$sheetXml_t+"<sheetViews><sheetView tabSelected=\"1\" workbookViewId=\"0\">"+$paneXml_t+"</sheetView></sheetViews>"
$sheetXml_t:=$sheetXml_t+"<sheetFormatPr defaultRowHeight=\"15\"/>"+$width_t
$sheetXml_t:=$sheetXml_t+"<sheetData>"+$rowsXml_co.join("")+"</sheetData></worksheet>"

// Styles: 0 default of the sheet (never bordered), 1 header (bold, centered, wrapped), 2 text, 3 number, 4 amount #,##0.00, 5 date
// The borders are in the styles 1 to 5 only, so only the cells written in the sheet are bordered, not the whole document.
$stylesXml_t:="<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"
$stylesXml_t:=$stylesXml_t+"<styleSheet xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\">"
$stylesXml_t:=$stylesXml_t+"<numFmts count=\"1\"><numFmt numFmtId=\"164\" formatCode=\"#,##0.00\"/></numFmts>"
$stylesXml_t:=$stylesXml_t+"<fonts count=\"2\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font><font><b/><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts>"
$stylesXml_t:=$stylesXml_t+"<fills count=\"2\"><fill><patternFill patternType=\"none\"/></fill><fill><patternFill patternType=\"gray125\"/></fill></fills>"
$stylesXml_t:=$stylesXml_t+"<borders count=\"2\"><border><left/><right/><top/><bottom/><diagonal/></border>"
$stylesXml_t:=$stylesXml_t+"<border><left style=\"thin\"><color auto=\"1\"/></left><right style=\"thin\"><color auto=\"1\"/></right><top style=\"thin\"><color auto=\"1\"/></top><bottom style=\"thin\"><color auto=\"1\"/></bottom><diagonal/></border></borders>"
$stylesXml_t:=$stylesXml_t+"<cellStyleXfs count=\"1\"><xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\"/></cellStyleXfs>"
$value_t:=$isCellsBordered_b ? "1" : "0"
$stylesXml_t:=$stylesXml_t+"<cellXfs count=\"6\">"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\"0\" xfId=\"0\"/>"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"0\" fontId=\"1\" fillId=\"0\" borderId=\""+$value_t+"\" xfId=\"0\" applyFont=\"1\" applyBorder=\"1\" applyAlignment=\"1\"><alignment horizontal=\"center\" vertical=\"center\" wrapText=\"1\"/></xf>"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\""+$value_t+"\" xfId=\"0\" applyBorder=\"1\"/>"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"0\" fontId=\"0\" fillId=\"0\" borderId=\""+$value_t+"\" xfId=\"0\" applyBorder=\"1\"/>"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"164\" fontId=\"0\" fillId=\"0\" borderId=\""+$value_t+"\" xfId=\"0\" applyNumberFormat=\"1\" applyBorder=\"1\"/>"
$stylesXml_t:=$stylesXml_t+"<xf numFmtId=\"14\" fontId=\"0\" fillId=\"0\" borderId=\""+$value_t+"\" xfId=\"0\" applyNumberFormat=\"1\" applyBorder=\"1\"/>"
$stylesXml_t:=$stylesXml_t+"</cellXfs><cellStyles count=\"1\"><cellStyle name=\"Normal\" xfId=\"0\" builtinId=\"0\"/></cellStyles></styleSheet>"

// Write the package files in a temporary folder
$temporaryPath_t:=Temporary folder
$temporary_fl:=($temporaryPath_t="") ? $destination_fi.parent : Folder($temporaryPath_t; fk platform path)
$temporary_fl:=$temporary_fl.folder("KR_xlsx_"+Generate UUID)
$created_b:=$temporary_fl.folder("_rels").create()
$created_b:=$temporary_fl.folder("xl/_rels").create()
$created_b:=$temporary_fl.folder("xl/worksheets").create()

$temporary_fl.file("[Content_Types].xml").setText("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?><Types xmlns=\"http://schemas.openxmlformats.org/package/2006/content-types\"><Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"xm"+"l\" ContentType=\"application/xml\"/><Override PartName=\"/xl/workbook.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml\"/><Override PartName=\"/xl/worksheets/sheet1.xml\" ContentType=\"application/vnd.openxmlformat"+"s-officedocument.spreadsheetml.worksheet+xml\"/><Override PartName=\"/xl/styles.xml\" ContentType=\"application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml\"/></Types>")
$temporary_fl.file("_rels/.rels").setText("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument"+"\" Target=\"xl/workbook.xml\"/></Relationships>")
$temporary_fl.file("xl/workbook.xml").setText("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?><workbook xmlns=\"http://schemas.openxmlformats.org/spreadsheetml/2006/main\" xmlns:r=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships\"><sheets><sheet name=\""+$escapeXml_f.call(Null; $firstSheetName_t)+"\" sheetId=\"1\" r:id=\"rId1\"/></sheets></workbook>")
$temporary_fl.file("xl/_rels/workbook.xml.rels").setText("<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?><Relationships xmlns=\"http://schemas.openxmlformats.org/package/2006/relationships\"><Relationship Id=\"rId1\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet\" Tar"+"get=\"worksheets/sheet1.xml\"/><Relationship Id=\"rId2\" Type=\"http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles\" Target=\"styles.xml\"/></Relationships>")
$temporary_fl.file("xl/styles.xml").setText($stylesXml_t)
$temporary_fl.file("xl/worksheets/sheet1.xml").setText($sheetXml_t)

// Zip the folder content into the .xlsx file
$created_b:=$destination_fi.parent.create()
$zip_ob:=ZIP Create archive($temporary_fl; $destination_fi; ZIP Without enclosing folder)

$temporary_fl.delete(Delete with contents)

If (($zip_ob.success=True) && $destination_fi.exists)
	$result_ob.success:=True
Else 
	$result_ob.errorMessage:=($zip_ob=Null) ? "The document could not be created." : "The document could not be created: "+String($zip_ob.statusText)
	return $result_ob
End if 

// Offer to open the location of the saved document
If ($isToOfferToRevealInFinder_b && $destination_fi.exists)
	CONFIRM("The document “"+$destination_fi.fullName+"” is saved. Do you want to open its location?")
	If (OK=1)
		SHOW ON DISK($destination_fi.platformPath)
	End if 
End if 

return $result_ob
