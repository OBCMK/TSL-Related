#Version 8
#BeginDescription
KR: 25-3-05: Added the text direction as second grip. Also autoremove implemented.
AS: 18-05-09: Insert through wall definition implemented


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
U(1,"mm");

if (_bOnInsert  ) {
	_Element.append(getElement());
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

        TslInst tslAttached[0];
        tslAttached = el.tslInst();
        int bFound = FALSE;
        for (int t=0; t<tslAttached.length(); t++) {
          if (tslAttached[t].scriptName()=="SingleText") {
           tslAttached[t].dbErase();// bFound = TRUE; break;
          }
        }

	CoordSys csEl = el.coordSys();

	ElemText elTexts[] = el.elemTexts();

	for (int t=0; t<elTexts.length(); t++) {

		ElemText txt = elTexts[t];
		Point3d ptT = txt.ptOrg();
		Vector3d vecUp = txt.vecDir();
		
		String sCode = txt.code();
		
		
		// calculate the text direction
		Vector3d vecDir = vecUp.crossProduct(csEl.vecZ()); 
		
		if( sCode == "WINDOW" )
			ptT += csEl.vecX() * U(400);
		
		// check the validity of the vecUp. (temporary bugfix, because the vecDir should always be !=0
		if (vecDir.length()<U(0.01)) {
			// the vector has 0 length, so find the direction from somewhere else.
			PlaneProfile prof = el.profNetto(0); // prof of zone 0
			
			Point3d ptP1 = prof.closestPointTo(ptT);
			vecUp = ptT - ptP1;
			vecDir = vecUp.crossProduct(csEl.vecZ()); 
			vecDir.normalize();
		}
		
		// check2 the validity of the vecUp. (temporary bugfix, because the vecDir should always be !=0
		if (vecDir.length()<U(0.01)) {
			// the vector has 0 length, so find the direction from somewhere else.
			PlaneProfile prof = el.profNetto(0); // prof of zone 0
			// find 2 close point on the profile of the element
			Point3d ptP1 = prof.closestPointTo(ptT + U(0.1)*csEl.vecX());
			Point3d ptP2 = prof.closestPointTo(ptT + U(0.1)*csEl.vecY());
			vecDir = ptP2-ptP1;
		}
		
		vecDir.normalize();
		
		Beam lstBeams[0];
   		int lstPropInt[0];
  		double lstPropDouble[0];
  		String lstPropString[0];
		Point3d lstPoints[0];
		Element lstElement[0];

  		lstPoints.append( ptT ); 
		lstPoints.append( ptT + U(200)*vecDir ); // add second point to determine text direction
		lstPropString.append(txt.text());
		lstPropDouble.append(txt.dH());
 		lstElement.append(el);

		TslInst TSLTextSingle;
		TSLTextSingle.dbCreate("SingleText",_XU,_YU,lstBeams, lstElement,lstPoints ,lstPropInt ,lstPropDouble, lstPropString );

	}
	
if( _bOnElementConstructed )
	eraseInstance();







#End
#BeginThumbnail









#End
