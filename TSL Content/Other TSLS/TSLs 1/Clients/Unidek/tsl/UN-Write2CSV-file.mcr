#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050902
* Change: First version
*
* Revised: Anno Sportel 051018
* Change: Make file name a property
*
*/

PropString sCSVFileName(0, projectName(), T("Save CSV file as...")); 

if( _bOnInsert ){
	
	showDialogOnce();
	
	String arSCharNotAllowed[] = {"\"", "\\"};
	for( int i=0;i<arSCharNotAllowed.length();i++ ){
		String sCharNotAllowed = arSCharNotAllowed[i];
		if( sCSVFileName.find(sCharNotAllowed,0) != -1 ){
			reportError("\nFilename cannot include: " + sCSVFileName + "!");
		}
	}
		
	String sDwgFullName = dwgFullName();
	String sPath = sDwgFullName.left(sDwgFullName.length() - 4);
	String sFile = sPath;
	sFile.trimRight(dwgName());
	sFile = sFile + sCSVFileName + ".CSV";
	
	reportMessage("Paneellijst is weggeschreven naar: "+sFile);
	spawn("", _kPathHsbInstall+"\\HsbUnidek.exe", sPath + "_Numbered.xml;"+sCSVFileName,"");

	eraseInstance();
	return;
}


#End
#BeginThumbnail


#End
