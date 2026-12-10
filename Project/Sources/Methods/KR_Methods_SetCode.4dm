//%attributes = {"lang":"en"}
#DECLARE

If (False)
	KR_Methods_SetCode
End if 

// Rewrites the code of every method with METHOD SET CODE and restores the date and time of the .4dm file.
// When METHOD SET CODE saves a method, it writes the code according to the "tokenizedText" element of the .4DProject file.
// See https://developer.4d.com/docs/Concepts/methods#disabling-tokenization
// See https://blog.4d.com/saving-project-source-code-without-tokens/

ARRAY TEXT($fileNames_at; 0)
ARRAY TEXT($code_at; 0)
var $code_t : Text
var $modificationDate_d : Date
var $modificationTime_h : Time

var $methodType_l : Integer
var $tablePtr_pt : Pointer
var $objectName_t : Text
var $formObjectName_t : Text

var $comments_t : Text

var $attributeInvisible_b; $attributePublishedWeb_b; $attributePublishedSOAP_b\
; $attributePublishedWSDL_b; $attributeShared_b; $attributePublishedSQL_b; $attributeExecuteOnServer_b

var $isDocumentLocked_b; $isDocumentInvisible_b : Boolean
var $documentCreatedOn_d; $documentModifiedOn_d : Date
var $documentCreatedAt_h; $documentModifiedAt_h : Time

var $loop_l; $messageWindow_l : Integer
var $filename_t; $currentPath_t; $documentPath_t : Text
var $isDocumentExists_b : Boolean

var $sources_fl : 4D.Folder
var $currentFile_fi : 4D.File
var $handle_fh : 4D.FileHandle

$sources_fl:=Folder(fk database folder).folder("Project").folder("Sources")

METHOD GET PATHS(Path all objects; $fileNames_at)

$messageWindow_l:=Open window(10; 60; 610; 142; Movable dialog box; "Method Set Code")
GOTO XY(2; 1)
MESSAGE("Method Set Code ...")

For ($loop_l; 1; Size of array($fileNames_at))
	If (($loop_l=1) | (Mod($loop_l; 50)=0) | ($loop_l=Size of array($fileNames_at)))
		ERASE WINDOW($messageWindow_l)
		GOTO XY(2; 1)
		MESSAGE("Method Set Code ("+String(Size of array($fileNames_at))+" / "+String($loop_l)+") ...")
	End if 
	
	$filename_t:=$fileNames_at{$loop_l}
	
	//[databaseMethod]
	//[projectForm]
	//[tableForm]
	//[trigger]
	
	METHOD GET MODIFICATION DATE($filename_t; $modificationDate_d; $modificationTime_h)
	METHOD GET COMMENTS($filename_t; $comments_t)
	
	$methodType_l:=0
	$objectName_t:=""
	$formObjectName_t:=""
	
	Case of 
		: ($filename_t="[class]/@")
			
		Else 
			METHOD RESOLVE PATH($filename_t; $methodType_l; $tablePtr_pt; $objectName_t; $formObjectName_t)
			
	End case 
	
	Case of 
		: ($filename_t="[class]/@")
			
		: ($filename_t="[databaseMethod]/@")
			
		: ($filename_t="[trigger]/@")
			
		: ($filename_t="[tableForm]/@")
			
		: ($filename_t="[projectForm]/@")
			
		Else 
			$attributeInvisible_b:=METHOD Get attribute($filename_t; Attribute invisible)
			$attributePublishedWeb_b:=METHOD Get attribute($filename_t; Attribute published Web)
			$attributePublishedSOAP_b:=METHOD Get attribute($filename_t; Attribute published SOAP)
			$attributePublishedWSDL_b:=METHOD Get attribute($filename_t; Attribute published WSDL)
			$attributeShared_b:=METHOD Get attribute($filename_t; Attribute shared)
			$attributePublishedSQL_b:=METHOD Get attribute($filename_t; Attribute published SQL)
			$attributeExecuteOnServer_b:=METHOD Get attribute($filename_t; Attribute executed on server)
	End case 
	
	Case of 
		: ($filename_t="[class]/@")
			$currentPath_t:=Replace string($filename_t; "[class]"; "Classes")
		: ($filename_t="[databaseMethod]/@")
			$currentPath_t:=Replace string($filename_t; "[databaseMethod]"; "DatabaseMethods")
		: ($filename_t="[trigger]/@")
			$currentPath_t:="Triggers/table_"+String(Table($tablePtr_pt))
		: ($filename_t="[tableForm]/@")
			$currentPath_t:=Replace string($filename_t; "[tableForm]"; "TableForms")
			
		: ($filename_t="[projectForm]/@")
			$currentPath_t:=Replace string($filename_t; "[projectForm]"; "Forms")
			
		Else 
			$currentPath_t:="Methods"+"/"+$filename_t
	End case 
	
	Case of 
		: ($formObjectName_t#"")
			$currentPath_t:=Replace string($currentPath_t; $objectName_t+"/"+$formObjectName_t; $objectName_t+"/ObjectMethods/"+$formObjectName_t)
	End case 
	
	$currentPath_t:=Replace string($currentPath_t; "/"; Folder separator)
	
	If (Is nil pointer($tablePtr_pt)=False)
		If ($currentPath_t=("TableForms"+Folder separator+Table name($tablePtr_pt)+"@"))
			$currentPath_t:=Replace string($currentPath_t; Folder separator+Table name($tablePtr_pt)+Folder separator; Folder separator+String(Table($tablePtr_pt))+Folder separator)
		End if 
	End if 
	
	If ($currentPath_t=("@"+Folder separator+"{formMethod}"))
		$currentPath_t:=Replace string($currentPath_t; Folder separator+"{formMethod}"; Folder separator+"method")
	End if 
	
	$currentFile_fi:=File($sources_fl.platformPath+$currentPath_t+".4dm"; fk platform path)
	
	$isDocumentExists_b:=$currentFile_fi.exists
	If ($isDocumentExists_b=False)
		
	Else 
		$documentPath_t:=$currentFile_fi.platformPath
		
		$isDocumentLocked_b:=($currentFile_fi.isWritable=False)
		$isDocumentInvisible_b:=$currentFile_fi.hidden
		$documentCreatedOn_d:=$currentFile_fi.creationDate
		$documentCreatedAt_h:=$currentFile_fi.creationTime
		$documentModifiedOn_d:=$currentFile_fi.modificationDate
		$documentModifiedAt_h:=$currentFile_fi.modificationTime
		
		// Skip the method if the file is locked, read-only or cannot be opened for writing (for example opened elsewhere)
		If ($currentFile_fi.isWritable=False)
			continue
		End if 
		$handle_fh:=Null
		$handle_fh:=Try($currentFile_fi.open("append"))
		If ($handle_fh=Null)
			continue
		End if 
		$handle_fh:=Null  // closes the file
	End if 
	
	METHOD GET CODE($filename_t; $code_t)
	METHOD SET CODE($filename_t; $code_t)
	
	If ($isDocumentExists_b)
		SET DOCUMENT PROPERTIES($documentPath_t; $isDocumentLocked_b; $isDocumentInvisible_b\
			; $documentCreatedOn_d; $documentCreatedAt_h; $documentModifiedOn_d; $documentModifiedAt_h)
		
	End if 
	
End for 

CLOSE WINDOW($messageWindow_l)
