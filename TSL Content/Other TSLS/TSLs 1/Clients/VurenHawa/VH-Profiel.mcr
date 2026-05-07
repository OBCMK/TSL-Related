#Version 7
#BeginDescription
TSL om bepaalde balken te vergelijken op profiel
---------------------------------------------------------------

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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 070306
* Change: First revision
*
*/

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	PrEntity ssE("\nSelecteer een aantal elementen",Element());
	if(ssE.go()){
		_Element.append(ssE.elementSet());
	}

	return;
}

if( _Element.length()==0 ){eraseInstance();return;}

Beam arBm[0];
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	arBm.append(el.beam());	
}

double arDIdentifier[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	Body bdBm = bm.realBody();
	
	double dIdentifier = 0;
	
	PlaneProfile ppSection = bdBm.getSlice(Plane(bm.ptCen(), bm.vecX()));
	ppSection.vis(i);
//	bdBm.vis(i);
	PLine arPLine[] = ppSection.allRings();
	for( int j=0;j<arPLine.length();j++ ){
		PLine pl = arPLine[j];
		Point3d arPtPLine[] = pl.vertexPoints(TRUE);
		if( arPtPLine.length() == 0 )return;
		Point3d ptPrev = arPtPLine[0];
		dIdentifier += (ptPrev - bm.ptCen()).length();
		for( int k=1;k<arPtPLine.length();k++ ){
			Point3d pt = arPtPLine[k];
			if( (ptPrev - pt).length()<U(1) )continue;
			pt.vis(k);
			double dDist = (pt - bm.ptCen()).length();
			dIdentifier += dDist;
			ptPrev = pt;
		}
	}
	
	arDIdentifier.append(dIdentifier);
}

//Sort on identifier
Beam bmSort;
double dSort;
for(int s1=1;s1<arDIdentifier.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		int bSort = arDIdentifier[s11] < arDIdentifier[s2];
		if( bSort ){
			bmSort = arBm[s2];				arBm[s2] = arBm[s11];							arBm[s11] = bmSort;
			dSort = arDIdentifier[s2];		arDIdentifier[s2] = arDIdentifier[s11];		arDIdentifier[s11] = dSort;

			s11=s2;
		}
	}
}

//Id the beams; start with 1
int nId = 1;
if( arBm.length() == 0 || arDIdentifier.length() == 0 ){
	return;
}

double dEps = U(0.01,"mm");//Allowed difference between beams.
double dPrevIdentifier = arDIdentifier[0];
arBm[0].setGrade(nId);
//arBm[0].realBody().vis();
for(int i=1;i<arDIdentifier.length();i++){
	double dThisIdentifier = arDIdentifier[i];
	Beam bm = arBm[i];
	bm.realBody().vis(nId);
//	bm.ptCen().vis(i);
	double dDiffBetweenIdentifier = abs(dThisIdentifier - dPrevIdentifier);
	if( dDiffBetweenIdentifier > dEps ){
		nId++;
	}
	bm.setGrade(nId);
	
	dPrevIdentifier = dThisIdentifier;
}

reportMessage("\n"+nId+" verschillende profielen genummerd.");
eraseInstance();
#End
#BeginThumbnail

#End
