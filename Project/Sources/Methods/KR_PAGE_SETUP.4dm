//%attributes = {}
#DECLARE($table_pt : Pointer; $form_t : Text)

If (False)
	KR_PAGE_SETUP  // ($table_pt : Pointer; $form_t : Text), replaces _O_PAGE SETUP
	
	// Example with a table form (the variables are the method parameters, declared by #DECLARE)
	$table_pt:=->[Employees]
	$form_t:="OutputForm"
	KR_PAGE_SETUP($table_pt; $form_t)
	PRINT SETTINGS
	OPEN PRINTING JOB
	// ... Print form ...
	CLOSE PRINTING JOB
	
	// Example with a project form: a nil pointer
	var $noTable_pt : Pointer
	KR_PAGE_SETUP($noTable_pt; "FilmsReport")
End if 

// Apply the page settings stored in a form (replaces _O_PAGE SETUP).
// Pass a nil pointer in $table_pt for a project form.
// Print the job with the > parameter, otherwise 4D resets these settings.

var $form_fi : 4D.File
var $page_ob : Object
var $path_t : Text

If (Is nil pointer($table_pt))
	$path_t:="/SOURCES/Forms/"
Else 
	$path_t:="/SOURCES/TableForms/"+String(Table($table_pt))+"/"
End if 
$form_fi:=File($path_t+$form_t+"/form.4DForm")

If ($form_fi.exists)
	$page_ob:=JSON Parse($form_fi.getText()).pageFormat
	If ($page_ob=Null)
		$page_ob:=New object
	End if 
	
	If ($page_ob.paperName#Null)
		SET PRINT OPTION(Paper option; String($page_ob.paperName))
	End if 
	
	// Always set both: print options persist for the whole session
	SET PRINT OPTION(Orientation option; Choose(String($page_ob.orientation)="landscape"; 2; 1))
	SET PRINT OPTION(Scale option; Choose($page_ob.scale=Null; 100; $page_ob.scale))
End if 
