#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.08.2009  -  version 1.00
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl takes care of the placement of the "JBL-Balklaag" tsl
/// </summary>

/// <insert>
/// Inserted by "JBL-Balklaag Plaatsen"
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="17.08.2009"></version>

/// <history>
/// AS - 1.00 - 17.08.2009 - Pilot version
/// </history>

U(1,"mm");

PropDouble DiepteZ(0,U(7), "Diepte Zij");
PropDouble DiepteB(1,U(7), "Diepte Boven");
PropDouble DiepteO(2,U(7), "Diepte Onder");

String arYN[]={"No","Yes"};
PropString pSplit(0,arYN, "Split or Join balk");

PropDouble dDoveCutBack(3,U(20), "Dovetail cutback");

PropDouble dSplitMargin(4, U(15), "Splits marge");

if (_bOnInsert) {	
	_Element.append(getElement());
	
	PrEntity ssE(T("|Select a set of beams|"), Beam());
	if( ssE.go() ){
		_Beam = ssE.beamSet();
		//Show dialog
		showDialog();
	}
}

if( _Element.length() == 0 || _Beam.length() == 0 ){
	eraseInstance();
	return;
}
_Pt0 = _Element[0].ptOrg();
Display dp(-1);
dp.textHeight(U(50));
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0, _kDevice);

if( _bOnInsert || _bOnElementConstructed ){
	//Insert slave tsls
	String strScriptName = "JBL-Balklaag";
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Point3d lstPoints[0];
	
	int lstPropInt[0];
	double lstPropDouble[] = {
		DiepteZ,
		DiepteB,
		DiepteO,
		dDoveCutBack,dSplitMargin
	};
	String lstPropString[] = {
		pSplit
	};
	
	for( int i=0;i<_Beam.length();i++ ){
		Beam bm = _Beam[i];
		lstBeams.setLength(0);
		lstBeams.append(bm);
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, _Element,lstPoints, lstPropInt, lstPropDouble,lstPropString );
	}
}

#End
#BeginThumbnail

#End
