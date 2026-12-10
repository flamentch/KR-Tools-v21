//%attributes = {"lang":"en"}
#DECLARE

If (False:C215)
	KR_Methods_SetCode
End if 

// Rewrites the code of every method with METHOD SET CODE and restores the date and time of the .4dm file.
// When METHOD SET CODE saves a method, it writes the code according to the "tokenizedText" element of the .4DProject file.
// See https://developer.4d.com/docs/Concepts/methods#disabling-tokenization
// See https://blog.4d.com/saving-project-source-code-without-tokens/

ARRAY TEXT:C222($fileNames_at; 0)
ARRAY TEXT:C222($code_at; 0)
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

var $sources_fl : 4D:C1709.Folder
var $currentFile_fi : 4D:C1709.File
var $handle_fh : 4D:C1709.FileHandle

$sources_fl:=Folder:C1567(fk database folder:K87:14).folder("Project").folder("Sources")

METHOD GET PATHS:C1163(Path all objects:K72:16; $fileNames_at)

$messageWindow_l:=Open window:C153(10; 60; 610; 142; Movable dialog box:K34:7; "Method Set Code")
GOTO XY:C161(2; 1)
MESSAGE:C88("Method Set Code ...")

For ($loop_l; 1; Size of array:C274($fileNames_at))
	If (($loop_l=1) | (Mod:C98($loop_l; 50)=0) | ($loop_l=Size of array:C274($fileNames_at)))
		ERASE WINDOW:C160($messageWindow_l)
		GOTO XY:C161(2; 1)
		MESSAGE:C88("Method Set Code ("+String:C10(Size of array:C274($fileNames_at))+" / "+String:C10($loop_l)+") ...")
	End if 
	
	$filename_t:=$fileNames_at{$loop_l}
	
	//[databaseMethod]
	//[projectForm]
	//[tableForm]
	//[trigger]
	
	METHOD GET MODIFICATION DATE:C1170($filename_t; $modificationDate_d; $modificationTime_h)
	METHOD GET COMMENTS:C1189($filename_t; $comments_t)
	
	$methodType_l:=0
	$objectName_t:=""
	$formObjectName_t:=""
	
	Case of 
		: ($filename_t="[class]/@")
			
		Else 
			METHOD RESOLVE PATH:C1165($filename_t; $methodType_l; $tablePtr_pt; $objectName_t; $formObjectName_t)
			
	End case 
	
	Case of 
		: ($filename_t="[class]/@")
			
		: ($filename_t="[databaseMethod]/@")
			
		: ($filename_t="[trigger]/@")
			
		: ($filename_t="[tableForm]/@")
			
		: ($filename_t="[projectForm]/@")
			
		Else 
			$attributeInvisible_b:=METHOD Get attribute:C1169($filename_t; Attribute invisible:K72:6)
			$attributePublishedWeb_b:=METHOD Get attribute:C1169($filename_t; Attribute published Web:K72:7)
			$attributePublishedSOAP_b:=METHOD Get attribute:C1169($filename_t; Attribute published SOAP:K72:8)
			$attributePublishedWSDL_b:=METHOD Get attribute:C1169($filename_t; Attribute published WSDL:K72:9)
			$attributeShared_b:=METHOD Get attribute:C1169($filename_t; Attribute shared:K72:10)
			$attributePublishedSQL_b:=METHOD Get attribute:C1169($filename_t; Attribute published SQL:K72:11)
			$attributeExecuteOnServer_b:=METHOD Get attribute:C1169($filename_t; Attribute executed on server:K72:12)
	End case 
	
	Case of 
		: ($filename_t="[class]/@")
			$currentPath_t:=Replace string:C233($filename_t; "[class]"; "Classes")
		: ($filename_t="[databaseMethod]/@")
			$currentPath_t:=Replace string:C233($filename_t; "[databaseMethod]"; "DatabaseMethods")
		: ($filename_t="[trigger]/@")
			$currentPath_t:="Triggers/table_"+String:C10(Table:C252($tablePtr_pt))
		: ($filename_t="[tableForm]/@")
			$currentPath_t:=Replace string:C233($filename_t; "[tableForm]"; "TableForms")
			
		: ($filename_t="[projectForm]/@")
			$currentPath_t:=Replace string:C233($filename_t; "[projectForm]"; "Forms")
			
		Else 
			$currentPath_t:="Methods"+"/"+$filename_t
	End case 
	
	Case of 
		: ($formObjectName_t#"")
			$currentPath_t:=Replace string:C233($currentPath_t; $objectName_t+"/"+$formObjectName_t; $objectName_t+"/ObjectMethods/"+$formObjectName_t)
	End case 
	
	$currentPath_t:=Replace string:C233($currentPath_t; "/"; Folder separator:K24:12)
	
	If (Is nil pointer:C315($tablePtr_pt)=False:C215)
		If ($currentPath_t=("TableForms"+Folder separator:K24:12+Table name:C256($tablePtr_pt)+"@"))
			$currentPath_t:=Replace string:C233($currentPath_t; Folder separator:K24:12+Table name:C256($tablePtr_pt)+Folder separator:K24:12; Folder separator:K24:12+String:C10(Table:C252($tablePtr_pt))+Folder separator:K24:12)
		End if 
	End if 
	
	If ($currentPath_t=("@"+Folder separator:K24:12+"{formMethod}"))
		$currentPath_t:=Replace string:C233($currentPath_t; Folder separator:K24:12+"{formMethod}"; Folder separator:K24:12+"method")
	End if 
	
	$currentFile_fi:=File:C1566($sources_fl.platformPath+$currentPath_t+".4dm"; fk platform path:K87:2)
	
	$isDocumentExists_b:=$currentFile_fi.exists
	If ($isDocumentExists_b=False:C215)
		
	Else 
		$documentPath_t:=$currentFile_fi.platformPath
		
		$isDocumentLocked_b:=($currentFile_fi.isWritable=False:C215)
		$isDocumentInvisible_b:=$currentFile_fi.hidden
		$documentCreatedOn_d:=$currentFile_fi.creationDate
		$documentCreatedAt_h:=$currentFile_fi.creationTime
		$documentModifiedOn_d:=$currentFile_fi.modificationDate
		$documentModifiedAt_h:=$currentFile_fi.modificationTime
		
		// Skip the method if the file is locked, read-only or cannot be opened for writing (for example opened elsewhere)
		If ($currentFile_fi.isWritable=False:C215)
			continue
		End if 
		$handle_fh:=Null:C1517
		$handle_fh:=Try($currentFile_fi.open("append"))
		If ($handle_fh=Null:C1517)
			continue
		End if 
		$handle_fh:=Null:C1517  // closes the file
	End if 
	
	METHOD GET CODE:C1190($filename_t; $code_t)
	METHOD SET CODE:C1194($filename_t; $code_t)
	
	If ($isDocumentExists_b)
		SET DOCUMENT PROPERTIES:C478($documentPath_t; $isDocumentLocked_b; $isDocumentInvisible_b\
			; $documentCreatedOn_d; $documentCreatedAt_h; $documentModifiedOn_d; $documentModifiedAt_h)
		
	End if 
	
End for 

CLOSE WINDOW:C154($messageWindow_l)
