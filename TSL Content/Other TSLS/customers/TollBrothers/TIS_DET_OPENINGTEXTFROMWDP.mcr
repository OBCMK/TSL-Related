#Version 8
#BeginDescription
Verison 1.97 Work Around added for Wall Copy Bug
Version 1.96 changed the font
Version 1.95 edited dis reps
Version 1.9 Will delete TSL if no standard size is found.
Verison 1.8 Will Delete TIS_WAF_OpeningtextfromWDP from the element
v1.7: 09-Aug-2007: David Rueda (dr@hsb-cad.com): Bugfix on properties fixed
v1.6: 09-Aug-2007: David Rueda (dr@hsb-cad.com): 
                                     - Changed insertion: user will only get elements, not only openings allowed (To proper functionality)
                                     - Tsl will erase all other instances of same tsl.
v1.5: 08-Aug-2007: David Rueda (dr@hsb-cad.com): Assigning to element group
v: 1.4 23/Jul/2007: sr: wall and opening functionality
v: 1.3 23/Jul/2007: sr: add multi-opening functionality
v: 1.2 12/Jul/2007: sb: add reactor dependency on Opening
v: 1.1 12/Jul/2007: Uses Standard size description
v: 1.0 initial version  Date: 26/Jan/2001  Author: Alberto Jena (aj@hsb-cad.com)
*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 NORTH AMERICA

 The program may be used and/or copied only with the written
 permission from hsbSOFT N.V., or in accordance with
 the terms and conditions stipulated in the agreement/contract
 under which the program has been supplied.
 All rights reserved.
*************************************************************************







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 97
#KeyWords 
#BeginContents
Unit (1, "mm");
String sYesNo[]={T("|Yes|"),T("|No|")};
PropString sFlip(0,sYesNo,T("|Flip|"),1);
PropString sMirror(1,sYesNo,T("|Mirror|"),0);
PropDouble dOff(0,U(500,7),T("|Offset|") );

if (_bOnInsert)
{
	_Entity.append(getEntity(T("|Select a wall|")));
	return;
}

if (_Entity.length()==0)
{
	eraseInstance();
	return;
}

if(!_Entity[0].bIsKindOf(Wall()) || !_Entity[0].bIsValid()){
	eraseInstance();
	return;
}

Element el=_Entity[0].element();
if(!el.bIsValid()){
	eraseInstance();
	return;
}

//Deleting previous instances of this tsl
TslInst tslElAll[] = el.tslInstAttached();
for ( int i = 0; i < tslElAll.length(); i++){
	if ( tslElAll[i].scriptName() == scriptName() && tslElAll[i].handle() != _ThisInst.handle()){
		Element elTsl=tslElAll[i].element();
		String strEl;
		
		if(elTsl.bIsValid())strEl=elTsl.number();
		
		if(strEl==el.number()){
			eraseInstance();
			return;
		}
	}
}
Opening opW[0];
opW.append(el.opening());
setDependencyOnEntity(el);
assignToElementGroup(el,1,0,'Z');


if(opW.length()==0)
{
	reportMessage(T("|you should select an opening or a wall with openings|"));
	eraseInstance();
	return;
}

///See if it has the proper display
String arDReps[]=_ThisInst.dispRepNames();
String strDRep="Model";

if(arDReps.find("OPENING TEXT ONLY")>-1)	strDRep="OPENING TEXT ONLY";

else	 reportMessage("\nYou should create **OPENING TEXT ONLY** Display for the O-Type TSL's."+
					"\nOpening text will be visible in **Model** Display");





for(int i=0;i<opW.length();i++)
{
	String strMessage;
	strMessage=opW[i].standardSizeNameInUse();
	
	if(strMessage.length()<2){
		eraseInstance();
		return;
	}

	TslInst tslOpAll[] = opW[i].tslInstAttached();
	for ( int i = 0; i < tslOpAll.length(); i++){
		if(tslOpAll[i].scriptName() == "TIS_WAF_OpeningtextfromWDP")tslOpAll[i].dbErase();
	}
	
	//_Pt0 = opW[i].coordSys().ptOrg();
	Vector3d vecTextZ=opW[i].coordSys().vecZ();
	if(sFlip==T("|Yes|")){
	vecTextZ=-vecTextZ;
	}
	
	Vector3d vecTextX=_ZW.crossProduct(vecTextZ);
	if(sMirror==T("|Yes|")){
	vecTextX=-vecTextX;
	}
		
	
	
	
	
	PLine plOut = opW[i].plShape();
	Point3d ptExt[] = plOut.vertexPoints(TRUE);
	Point3d ptCenter;
	ptCenter.setToAverage(ptExt);
	
	Display dp(1);
	dp.showInDispRep(strDRep);
	dp.dimStyle("hsb-vport-block");
	dp.textHeight(U(90));
	
	dp.draw( strMessage, ptCenter-_ZW*opW[i].height()*0.5+vecTextZ*dOff, vecTextX, vecTextZ, 0,0);

}












#End
#BeginThumbnail















#End
