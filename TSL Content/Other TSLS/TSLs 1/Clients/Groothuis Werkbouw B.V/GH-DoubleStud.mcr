#Version 7
#BeginDescription
Deze tsl vervangt een 76 stijl door 2 stijltjes van 38 mm

		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	15.05.2009
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------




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
double dEps = Unit(.1,"mm");

double dStudToSplit = U(76);

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();

Beam arBm[] = el.beam();

for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	if( bm.dD(vxEl) != dStudToSplit )
		continue;
	
	bm.setD(vxEl, .5 * dStudToSplit);
	bm.transformBy(-vxEl * .25 * dStudToSplit);
	
	Beam bmCopy = bm.dbCopy();
	bmCopy.transformBy(vxEl * .5 * dStudToSplit);
}



#End
#BeginThumbnail


#End
