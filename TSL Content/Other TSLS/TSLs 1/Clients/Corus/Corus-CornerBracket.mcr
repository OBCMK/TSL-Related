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
String arSElementType[] = {T("Floor"), T("Ceiling")};
int arNElementType[] = { -1, 1};
PropString sElementType(0, arSElementType, T("Type of element"));
int nElementType = arNElementType[ arSElementType.find(sElementType,0) ];

if( _bOnInsert ){
	while( _Beam.length() < 2 ){
		String sCommand = T("Select a beam");
		if( _Beam.length() == 1 )sCommand = T("Select second beam");
		Beam bm = getBeam(sCommand);
		
		int bBmIsValid = TRUE;
		if( _Beam.length() == 1 ){
			if( bm.element() != _Beam[0].element() ){
				reportMessage(T("Beams are not in the same element."));
				bBmIsValid = FALSE; 
			}
			else if( bm.vecX().isParallelTo(_Beam[0].vecX()) ){
				reportMessage(T("\nWrong beam selected! Second beam is parallel to first beam."));
				bBmIsValid = FALSE;
			}
			else if( bm.name("beamcode").token(0) != "EB" ){
				reportMessage(T("\nWrong beam selected! Beamcode is not 'EB'."));
				bBmIsValid = FALSE;
			}
		}
		if( bBmIsValid )_Beam.append(bm);
	}
	showDialogOnce();
	return;
}

if( _Beam.length() != 2 ){eraseInstance(); return;}

Beam bm0 = _Beam[0];
Beam bm1 = _Beam[1];

Element el = bm0.element();

Line ln0(bm0.ptCen(), bm0.vecX());
_Pt0 = ln0.intersect(Plane(bm1.ptCen(), el.vecZ().crossProduct(bm1.vecX())),0);

//Define vectors
Vector3d vx0 = _Pt0 - bm0.ptCen();		vx0.normalize();
Vector3d vz0 = el.vecZ();
Vector3d vy0 = vz0.crossProduct(vx0);
vx0.vis(bm0.ptCen(), 1);
vy0.vis(bm0.ptCen(), 3);
vz0.vis(bm0.ptCen(), 150);

Vector3d vx1 = _Pt0 - bm1.ptCen();		vx1.normalize();
Vector3d vz1 = el.vecZ();
Vector3d vy1 = vz1.crossProduct(vx1);
vx1.vis(bm1.ptCen(), 1);
vy1.vis(bm1.ptCen(), 3);
vz1.vis(bm1.ptCen(), 150);

Point3d ptMin0 = bm0.ptRef() + bm0.vecX() * bm0.dLMin(); ptMin0.vis(1);
Point3d ptMax0 = bm0.ptRef() + bm0.vecX() * bm0.dLMax(); ptMax0.vis(2);
Point3d ptMin1 = bm1.ptRef() + bm1.vecX() * bm1.dLMin(); ptMin1.vis(3);
Point3d ptMax1 = bm1.ptRef() + bm1.vecX() * bm1.dLMax(); ptMax1.vis(4);

Point3d ptMp0 = ptMax0;
if( vx0.dotProduct( ptMax0 - ptMin0 ) < 0 )ptMp0 = ptMin0;ptMp0.vis(2);
Point3d ptMp1 = ptMax1;
if( vx1.dotProduct( ptMax1 - ptMin1 ) < 0 )ptMp1 = ptMin1;ptMp1.vis(2);

double dDx0 = vx0.dotProduct(ptMp1 - ptMp0) + 0.5 * bm1.dD(vx0);
double dDx1 = vx1.dotProduct(ptMp0 - ptMp1) + 0.5 * bm0.dD(vx1);
double dDz0 = bm0.dD(vz0);
double dThickness = U(8);

Point3d ptInsideCorner = ptMp0 - vx1 * vx1.dotProduct(ptMp0 - ptMp1);
MetalPart mpInside0(ptInsideCorner, vx0, vx1, vz0, dThickness, dDx1, dDz0, 1, 1, 0);
MetalPart mpInside1(ptInsideCorner, vx1, vx0, vz0, dThickness, dDx0, dDz0, 1, 1, 0);
Point3d ptOutsideCorner = ptInsideCorner + vx0 * dDx0 + vx1 * dDx1;
MetalPart mpOutside0(ptOutsideCorner, vx0, vx1, vz0, dThickness, dDx1, 0.5 * dDz0, -1, -1, nElementType);
MetalPart mpOutside1(ptOutsideCorner, vx1, vx0, vz0, dThickness, dDx0, 0.5 * dDz0, -1, -1, nElementType);

double dType = vz0.dotProduct( vx0.crossProduct(vx1) );
int nIndex;
double dTextHeight = 0.25 * dDx1;
if( dType > 0 ){
	if( dDx0 > dDx1 ){
		//Right
		nIndex = 0;
		if( sElementType == "Ceiling" )nIndex = 1; 
	}
	else{
		dTextHeight = 0.25 * dDx0;
		nIndex = 2;
		if( sElementType == "Ceiling" )nIndex = 3;
		//Left
	}	
}
else{
	if( dDx0 > dDx1 ){
		//Left
		nIndex = 2;
		if( sElementType == "Ceiling" )nIndex = 3;
	}
	else{

		//Right
		dTextHeight = 0.25 * dDx0;
		nIndex = 0;
		if( sElementType == "Ceiling" )nIndex = 1; 
	}
}

String arSDescription[0];											String arSArtNr[0];					String arSText[0];
arSDescription.append("Right hand corner bracket floor cassette");	arSArtNr.append("10008-0073-P2");	arSText.append("RB-F");
arSDescription.append("Right hand corner bracket ceiling cassette");	arSArtNr.append("10008-0074-P2");	arSText.append("RB-C");
arSDescription.append("Left hand corner bracket floor cassette");	arSArtNr.append("10008-0075-P2");	arSText.append("LB-F");
arSDescription.append("Left hand corner bracket ceiling cassette");	arSArtNr.append("10008-0076-P2");	arSText.append("LB-C");
String sDescription = arSDescription[nIndex];; 
String sArt = arSArtNr[nIndex];
String sText = arSText[nIndex];

Display dp(-1);
dp.textHeight( dTextHeight );
dp.draw(sText, _Pt0, el.vecX(), el.vecY(), 0, 0);

Map itemMapCornerBracket= Map();
itemMapCornerBracket.setString("DESCRIPTION", sDescription);
itemMapCornerBracket.setString("ARTICLENUMBER",sArt);
itemMapCornerBracket.setString("AMOUNT",1); 
itemMapCornerBracket.setString("MATERIAL", "MILD STEEL");
ElemItem itemCornerBracket(1, T("CORNER BRACKET"), _Pt0 , el.vecZ(), itemMapCornerBracket);
itemCornerBracket.setShow(_kNo);
el.addTool(itemCornerBracket);



#End
#BeginThumbnail


#End
