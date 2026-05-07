#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

//Name of satelite tsl; used to retrieve list of catalog entries from this satelite tsl.
String sScriptName = "GH-Electra";
String arSCatalogEntries[] = TslInst().getListOfCatalogNames(sScriptName);

//Array of catalog entries; used when satelite tsl's are created
String arSCatalogObject[0];
//Object 1
PropDouble dObject01(0,U(150), T("Offset object 1"));
PropString sCatalogObject01(0, arSCatalogEntries, T("Type electra object 1"),2);
arSCatalogObject.append(sCatalogObject01);
//Object 2
PropDouble dObject02(1,U(315), T("Offset object 2"));
PropString sCatalogObject02(1, arSCatalogEntries, T("Type electra object 2"),3);
arSCatalogObject.append(sCatalogObject02);
//Object 3
PropDouble dObject03(2,U(550), T("Offset object 3"));
PropString sCatalogObject03(2, arSCatalogEntries, T("Type electra object 3"),4);
arSCatalogObject.append(sCatalogObject03);
//Object 4
PropDouble dObject04(3,U(715), T("Offset object 4"));
PropString sCatalogObject04(3, arSCatalogEntries, T("Type electra object 4"),5);
arSCatalogObject.append(sCatalogObject04);

if( _bOnInsert ){
	//Only one insertcycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Select walls to place electrical objects in
	PrEntity ssE(T("Selecteer de wanden waar electra in geplaatst moet worden"), ElementWallSF());
	
	//Get elements from selection set
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//Show properties dialog with default values
	showDialogOnce("|_Default|");
	return;
}

	//Check if there are elements selected
	if( _Element.length() == 0 ){
		eraseInstance();
		return;
	}

	//Attributes for creation of satelite tsl
	GenBeam arGBm[0];
	int arPropInt[0];
	double arPropDouble[0];
	String arPropString[0];
	
	for( int e=0;e<_Element.length();e++ ){
		//element to apply electra on
		Element el = _Element[e];
	
		//coordsys
		CoordSys csEl = el.coordSys();
		Vector3d vx = csEl.vecX();
		Vector3d vy = csEl.vecY();
		Vector3d vz = csEl.vecZ();
		
		//Find points to place electra
		Point3d arPtObject[0];
		Point3d pt01 = el.ptOrg() + vx * dObject01;
		arPtObject.append(pt01);
		Point3d pt02 = el.ptOrg() + vx * dObject02;
		arPtObject.append(pt02);
		Point3d pt03 = el.ptOrg() + vx * dObject03;
		arPtObject.append(pt03);
		Point3d pt04 = el.ptOrg() + vx * dObject04;
		arPtObject.append(pt04);
	
		//Element to apply electra on
		Element arEl[0];
		arEl.append(el);
		//Insert electra for each point
		for( int i=0;i<arPtObject.length();i++ ){
			Point3d ptThisObject = arPtObject[i];
			Point3d arPt[0];
			arPt.append(ptThisObject);
			
			//Tsl for electra
			TslInst tslElectra;
			tslElectra.dbCreate(sScriptName, _XU, _YU, arGBm, arEl, arPt, arPropInt, arPropDouble, arPropString);	
			
			//Set catalog for this tsl
			String sCatalogThisObject = arSCatalogObject[i];
			
//			tslElectra.setCatalogFromPropValues(sCatalogThisObject);
			tslElectra.setPropValuesFromCatalog(sCatalogThisObject);
			tslElectra.transformBy(Vector3d(0,0,0));
		}	
	}

	//job done; eraseInstance.
	eraseInstance();


#End
#BeginThumbnail

#End
