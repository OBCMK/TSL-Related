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

if( _bOnInsert ){
	_Opening.append(getOpening(T("Select an opening")));
	
	return;
}

if( _Opening.length()==0 ){eraseInstance(); return;}

Opening op = _Opening[0];
Element el = op.element();
Beam arBm[] = el.beam();

PLine plOp=op.plShape();
Body bdOp(plOp, el.vecZ(), 0);
_Pt0 = bdOp.ptCen();

Beam bmHeader;
int bHeaderFound = FALSE;
Point3d ptMinHeader;
Point3d ptMaxHeader;
Beam arBmToStretch[0];
int arNBmTypeToStretch[] = 
{
	_kSFJackOverOpenig,
	_kSFSupportingBeam
};
Beam arBmTopPlate[0];
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	if( bm.type() == _kHeader && !bHeaderFound ){
		Point3d ptMin = bm.ptRef() + bm.vecX() * bm.dLMin();
		Point3d ptMax = bm.ptRef() + bm.vecX() * bm.dLMax();
		
		if( (el.vecX().dotProduct(_Pt0 - ptMin) * el.vecX().dotProduct(_Pt0 - ptMax)) < 0 ){
			bmHeader = bm;
			ptMinHeader = ptMin;
			ptMaxHeader = ptMax;
			bHeaderFound = TRUE;
		}
	}
	if( arNBmTypeToStretch.find(bm.type()) != -1 ){
		arBmToStretch.append(bm);
	}
	if( bm.type() == _kSFTopPlate ){
		arBmTopPlate.append(bm);
	}
}

if( !bHeaderFound )return;

bmHeader.transformBy(el.vecY() * U(38));

for( int i=0;i<arBmToStretch.length();i++ ){
	Beam bm = arBmToStretch[i];
	
	if( (el.vecX().dotProduct(bm.ptCen() - ptMinHeader)*el.vecX().dotProduct(bm.ptCen() - ptMaxHeader)) < 0 ){
		bm.stretchDynamicTo(bmHeader);
	}
}

Body bdHeader = bmHeader.realBody();
for(int i=0;i<arBmTopPlate.length();i++){
	Beam bm = arBmTopPlate[i];
	Body bdTopPlate = bm.realBody();
	if( bdTopPlate.hasIntersection(bdHeader) ){
		Point3d ptFrom = ptMinHeader;
		Point3d ptTo = ptMaxHeader;
		if( bm.vecX().dotProduct( ptMaxHeader - ptMinHeader ) > 0 ){
			ptFrom = ptMaxHeader;
			ptTo = ptMinHeader;
		}
		bm.dbSplit(ptFrom, ptTo);
	}
}

eraseInstance();


#End
#BeginThumbnail



#End
