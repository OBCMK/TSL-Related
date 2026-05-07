#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.01.2009  -  version 1.0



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
/// <summary lang=en>
/// This tsl labels the selected beams. It also gives those beams another color
/// </summary>

/// <property name="Label" lang=en>
/// set this text as a label to the beams.
/// </property>

/// <property name="Color" lang=en>
/// set this color as color to the beams.
/// </property>

/// <insert>
/// Select a set of beams
/// </insert>

/// History
/// Version 1.0   as@hsb-cad.com <mailto:as@hsb-cad.com>   13.01.2009
/// 


//Script uses mm
double dEps = U(.001,"mm");

//label
PropString sLabel(0, "MENIE", T("|Label|"));

//Color
PropInt nColor(0, 1, T("|Color|"));

String sDefaultLabel = "";
int nDefaultColor = 32;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
	showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more beams|"), Beam());
	if (ssE.go()) {
		_Beam = ssE.beamSet();
	}
	
	return;
}

//Check if there is a valid element present
if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

//Find beams with intersection with this profile.
for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];

	//Color and label beam if label is empty
	if( bm.label() == "" ){
		bm.setColor(nColor);
		bm.setLabel(sLabel);
	}
	else{
		bm.setColor(nDefaultColor);
		bm.setLabel(sDefaultLabel);
	}
}

eraseInstance();

#End
#BeginThumbnail

#End
