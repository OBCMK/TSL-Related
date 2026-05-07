#Version 8
#BeginDescription
v: 1.2 Views in display rep
v: 1.1 changed font
v: 1.0 initial version  Date: 26/Jan/2001  Author: Alberto Jena (aj@hsb-cad.com)






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
Unit (1, "mm");
String sYesNo[]={"Yes","No"};
PropString sFlip(0,sYesNo,"Flip",0);
PropString sMirror(1,sYesNo,"Mirror",0);
PropDouble dOff(0,U(500),"Offset");

if (_bOnInsert) {
	_Entity.append(getOpening());
	return;
}

if (_Entity.length()==0)
	eraseInstance();

Opening op= (Opening) _Entity[0];

if (!op.bIsValid()) return;

_Pt0 = op.coordSys().ptOrg();
Vector3d vecTextZ=op.coordSys().vecZ();
if(sFlip=="Yes"){
	vecTextZ=-vecTextZ;
}

Vector3d vecTextX=_ZW.crossProduct(vecTextZ);
if(sMirror=="Yes"){
	vecTextX=-vecTextX;
}
String strMessage;
if (_Map.hasMap("TOLL_BROS"))
{
	Map map1= _Map.getMap("TOLL_BROS");
	strMessage=map1.getString("WO_NAME");
}

PLine plOut = op.plShape();
Point3d ptExt[] = plOut.vertexPoints(TRUE);
Point3d ptCenter;
ptCenter.setToAverage(ptExt);

///See if it has the proper display
String arDReps[]=_ThisInst.dispRepNames();
String strDRep="Model";

if(arDReps.find("OPENING TEXT ONLY")>-1)	strDRep="OPENING TEXT ONLY";

else	 reportMessage("\nYou should create **OPENING TEXT ONLY** Display for the O-Type TSL's."+
					"\nOpening text will be visible in **Model** Display");



Display dp(1);
dp.showInDispRep(strDRep);
dp.dimStyle("hsb-vport-block");
dp.textHeight(U(90));

dp.draw( strMessage, ptCenter-_ZW*op.height()*0.5+vecTextZ*dOff, vecTextX, vecTextZ, 0,0);


/*
if(sFlip=="Yes")
	dp.draw( strMessage, ptCenter-_ZW*op.height()*0.5-vecTextZ*dOff, vecTextX, -vecTextZ, 0,0);
else
	dp.draw( strMessage, ptCenter-_ZW*op.height()*0.5+vecTextZ*dOff, vecTextX, -vecTextZ, 0,0);
*/





#End
#BeginThumbnail







#End
