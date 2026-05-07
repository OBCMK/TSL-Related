#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.03.2009  -  version 1.01








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl stretches beams with specified beamcodes from one element to a beam in an element next to it.
/// </summary>

/// <insert>
/// Select the two elements
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.01" date="13.03.2009"></version>

/// <history>
/// AS - 1.00 - 12.03.2009 	- Pilot version
/// AS - 1.01 - 13.03.2009 	- Assign new beams to eave element
/// </history>

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//This beam must be present
String arSBmCodeToStretch[] = {
	"M",
	"TENGEL",
	"T",
	"PANLAT",
	"P"
};

String arSBmCodeToStretchTo[] = {
	"RB1"
};

//Insert
if( _bOnInsert ){
	//Select elements
	Element elFirst = getElement(T("|Select an element|"));
	Element elSecond = getElement(T("|Select second element|"));
	
	int nNrOFAttempts = 0;
	while( elSecond.handle() == elFirst.handle() ){
		//Increase nr of attempts
		nNrOFAttempts++;
		
		//Reselect the second element
		elSecond = getElement(T("|Select second element|"));
		
		//Three attempts is the max..
		if( nNrOFAttempts > 2){
			reportWarning(TN("|No valid element selected!|"));
			eraseInstance();
			return;
		}
	}
	
	//Add selected elements to _Element
	_Element.setLength(0);
	_Element.append(elFirst);
	_Element.append(elSecond);
		
}

if( _Element.length() != 2 ){
	eraseInstance();
	return;
}

//This element
Element elMain = _Element[0];
Element elEave = _Element[1];

Beam arBmToStretch[0];
Beam arBmMain[] = elMain.beam();
for( int i=0;i<arBmMain.length();i++ ){
	Beam bm = arBmMain[i];
	String sBmCode = bm.beamCode().token(0);
	
	if( arSBmCodeToStretch.find(sBmCode) != -1 ){
		arBmToStretch.append(bm);
	}
}

Beam bmToStretchTo;
Beam arBmEave[] = elEave.beam();
for( int i=0;i<arBmEave.length();i++ ){
	Beam bm = arBmEave[i];
	String sBmCode = bm.beamCode().token(0);
	
	if( arSBmCodeToStretchTo.find(sBmCode) != -1 && bm.type() == _kDakBackEdge ){
		bmToStretchTo = bm;
//		bmToStretchTo.setColor(6);
		break;
	}
}

for( int i=0;i<arBmToStretch.length();i++ ){
	Beam bm = arBmToStretch[i];
//	bm.setColor(i+1);
	bm.stretchStaticTo(bmToStretchTo, _kStretchOnInsert );
	Beam bmCopy = bm.dbCopy();
	Cut ct1(elEave.ptOrg(), elEave.vecX());
	Cut ct2(elEave.ptOrg(), -elEave.vecX());
	
	bm.addToolStatic(ct1, _kStretchOnInsert);
	bmCopy.addToolStatic(ct2, _kStretchOnInsert);
	bmCopy.assignToElementGroup(elEave, TRUE, 0, 'Z');
}

//Jobs done
eraseInstance();

#End
#BeginThumbnail

#End
