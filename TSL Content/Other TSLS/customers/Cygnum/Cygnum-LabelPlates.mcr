#Version 7
#BeginDescription
This tsl labels the headbinder, the top- and the bottomplate.

Beams are labelled from right to left H1, H2, .. T1, T2, ... and B1, B2, ...
Startnumer is 1 for each element

		--------------------------------------------------------------------------------
			Version: 	1.0
			Date: 	28-06-2007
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
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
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
* Revised: Anno Sportel 28.06.2007 (v1.0)
* Change: First revision
*
*/

Unit (1,"mm");
double dEps = U(0.1);


//---------------------------------------------------------------------------------------------------------------------
//                                                                     Properties

//---------------------------------------------------------------------------------------------------------------------
//                                                                       Insert

if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance();return;}
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}


//---------------------------------------------------------------------------------------------------------------------
//                                              Define usefull set of vectors and array's, ...

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	_Pt0 = el.ptOrg();

	Beam arBm[] = el.beam();
	if( arBm.length() == 0 )return;

	//---------------------------------------------------------------------------------------------------------------------
	//                                                           Find beams to label

	int arNBmTypeToSplitTop[] = {
		_kSFTopPlate,
		_kTopPlate
	};
	int arNBmTypeToSplitBottom[] = {
		_kSFBottomPlate
	};
	Beam bmVTP;//Very top plate
	Beam bmTP;//Top plate
	Beam bmBP;//Bottom plate

	Beam arBmTop[0];
	
	Beam arBmVTP[0];
	Beam arBmTP[0];
	Beam arBmBP[0];
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( arNBmTypeToSplitTop.find(bm.type()) != -1 ){
			arBmTop.append(bm);
		}
		if( arNBmTypeToSplitBottom.find(bm.type()) != -1 ){
			arBmBP.append(bm);
		}
	}
	
	if( arBmTop.length() > 0 ){
		arBmTop = vy.filterBeamsPerpendicularSort(arBmTop);
		Beam bmTop = arBmTop[0];
		arBmTP.append(bmTop);
		for( int i=1;i<arBmTop.length();i++ ){
			Beam bm = arBmTop[i];
			if( vy.dotProduct(bm.ptCen() - bmTop.ptCen()) > U(1) ){
				arBmVTP.append(bm);
			}
			else{
				arBmTP.append(bm);
			}
		}
	}
	
	//Sort beams in Plate arrays from left to right
	Beam bmSort;
	for(int s1=1;s1<arBmBP.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			int bSort = vx.dotProduct(arBmBP[s2].ptCen() - arBmBP[s11].ptCen()) > dEps;
			if( bSort ){
				bmSort = arBmBP[s2];		arBmBP[s2] = arBmBP[s11];		arBmBP[s11] = bmSort;
	
				s11=s2;
			}
		}
	}

	for(int s1=1;s1<arBmTP.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			int bSort = vx.dotProduct(arBmTP[s2].ptCen() - arBmTP[s11].ptCen()) > dEps;
			if( bSort ){
				bmSort = arBmTP[s2];		arBmTP[s2] = arBmTP[s11];		arBmTP[s11] = bmSort;
	
				s11=s2;
			}
		}
	}
	
	for(int s1=1;s1<arBmVTP.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
			int bSort = vx.dotProduct(arBmVTP[s2].ptCen() - arBmVTP[s11].ptCen()) > dEps;
			if( bSort ){
				bmSort = arBmVTP[s2];		arBmVTP[s2] = arBmVTP[s11];		arBmVTP[s11] = bmSort;
	
				s11=s2;
			}
		}
	}

	//Label beams
	for( int i=0;i<arBmBP.length();i++ ){
		Beam bm = arBmBP[i];
		bm.setLabel("B"+(i+1));
	}

	for( int i=0;i<arBmTP.length();i++ ){
		Beam bm = arBmTP[i];
		bm.setLabel("T"+(i+1));
	}

	for( int i=0;i<arBmVTP.length();i++ ){
		Beam bm = arBmVTP[i];
		bm.setLabel("H"+(i+1));
	}
}

//---------------------------------------------------------------------------------------------------------------------
//                                                       Erase tsl. Beams are labelled

eraseInstance();

		
		
		



















#End
#BeginThumbnail

#End
