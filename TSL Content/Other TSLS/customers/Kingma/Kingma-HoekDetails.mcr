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
* Revised: Anno Sportel 050707
* Change:  First revision
*
* Revised: Anno Sportel 051025
* Change: Insert message box during insert
*              Erase tsl when details are overridden
*
*/

Unit(1,"mm");
double dEps = U(0.01);

if(_bOnInsert){
	//if( insertCycleCount() > 1 ){eraseInstance();return;}
	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect a set of elements",Element());

	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	
	reportNotice("\nNumber of elements selected: "+_Element.length());

	return;
}

if(_Element.length() == 0){ eraseInstance();return;}

Element arEl[0];
arEl.append(_Element);

for(int e=0;e<arEl.length();e++){
	Element el = arEl[e];
	
	ElementWallSF elWSF = (ElementWallSF)el;
	String sWallType = el.code();
	
	PLine plEl = el.plOutlineWall();
	Point3d arPtEl[] = plEl.vertexPoints(TRUE);

	Point3d arPtFront[0];
	Point3d arPtBack[0];
	for(int i=0;i<arPtEl.length();i++){
		Point3d pt = arPtEl[i];
		if( abs(el.vecZ().dotProduct(el.ptOrg() - pt)) < dEps ){
			arPtFront.append(pt);
		}
		else{
			arPtBack.append(pt);
		}
	}

	if(arPtFront.length() == 0 || arPtBack.length() == 0)return;

	Line lnElVecX(el.ptOrg(), el.vecX()); 
	arPtFront = lnElVecX.orderPoints(arPtFront);
	Point3d ptFrontLeft = arPtFront[0];
	Point3d ptFrontRight = arPtFront[arPtFront.length() - 1];
	arPtBack = lnElVecX.orderPoints(arPtBack);
	Point3d ptBackLeft = arPtBack[0];
	Point3d ptBackRight = arPtBack[arPtBack.length() - 1];

	Vector3d vZLeft(ptBackLeft - ptFrontLeft);
	vZLeft.normalize();
	double dAngleLeft = el.vecZ().angleTo(vZLeft, el.vecY());
	if( abs(sin(dAngleLeft)) > dEps ){
		elWSF.setConstrDetailLeft(sWallType + "D8");
	}
	Vector3d vZRight(ptFrontRight - ptBackRight);
	vZRight.normalize();
	double dAngleRight = el.vecZ().angleTo(vZRight, el.vecY());
	if( abs(sin(dAngleRight)) > dEps ){
		elWSF.setConstrDetailRight(sWallType + "D8");
	}
}
	
eraseInstance();
#End
#BeginThumbnail


#End
