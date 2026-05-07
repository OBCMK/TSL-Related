#Version 8
#BeginDescription
Gets beam information

v1.1: 15-Mar-2007: David Rueda (dr@hsb-cad.com) 
v1.0: 09-Feb-2007: David Rueda (dr@hsb-cad.com) 
         - Edited from help

*************************************************************************
 COPYRIGHT
 ---------
 Copyright (C) 2007 by
 hsbSOFT N.V.
 ECUADOR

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
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
double duperm = Unit(1,"m"); // calculates how much 1 m is in drawing units
double duperm3 = duperm*duperm*duperm; // calculate the volume scale factor

if(_bOnInsert){
	_Beam.append(getBeam("Select beam"));
	return;
}

if(_Beam.length()==0){
	reportMessage("No beam selected");
	return;
}


Unit(1,"mm"); // from now on use the mm as unit in this script
int i=0;

    if (_Beam[i].bIsValid()) { 

        String strBeam = "Information beam "+i;
        strBeam += "\n    volume:" + (_Beam[i].volume()/duperm3) + " m^3";
        strBeam += "\n    length:" + (_Beam[i].solidLength()/duperm) + " m";
        strBeam += "\n    grade:" + _Beam[i].name("grade");
        strBeam += "\n    profile:" + _Beam[i].name("profile");
        strBeam += "\n    material:" + _Beam[i].name("material");
        strBeam += "\n    label:" + _Beam[i].name("label");
        strBeam += "\n    sublabel:" + _Beam[i].name("sublabel");
        strBeam += "\n    sublabel2:" + _Beam[i].name("sublabel2");
        strBeam += "\n    beamcode:" + _Beam[i].name("beamcode");
        strBeam += "\n    type name:" + _Beam[i].name("type");
        strBeam += "\n    type number:" + _Beam[i].type();
        strBeam += "\n    information:" + _Beam[i].name("information");
        strBeam += "\n    name:" + _Beam[i].name("name");
        strBeam += "\n    posnumandtext:" + _Beam[i].name("posnumandtext");
        strBeam += "\n    posnum:" + _Beam[i].posnum();
        strBeam += "\n    layer:" + _Beam[i].name("layer");
        strBeam += "\n    hsbId:" + _Beam[i].name("hsbId");
        strBeam += "\n    module:" + _Beam[i].name("module");
        strBeam += "\n    bIsDummy:" + _Beam[i].bIsDummy();
        strBeam += "\n    color:" + _Beam[i].color();
        strBeam += "\n    bIsCutStraight(0):" + _Beam[i].bIsCutStraight(0);
        strBeam += "\n    bIsCutStraight(1):" + _Beam[i].bIsCutStraight(1);
        strBeam += "\n    bIsMyEnd(0):" + _Beam[i].bIsMyEnd(0);
        strBeam += "\n    bIsMyEnd(1):" + _Beam[i].bIsMyEnd(1);
        reportWarning(strBeam);
    }



eraseEntity();







#End
#BeginThumbnail








#End
