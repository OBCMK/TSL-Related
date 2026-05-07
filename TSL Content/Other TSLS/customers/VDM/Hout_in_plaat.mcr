#Version 8
#BeginDescription
Last modified by: Anno Sportel (annosportel@itwindustry.nl)
25.11.2009  -  version 1.6
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: ?
* version 1.0:	Pilot version
* date: 13.03.2009
* version 1.1:	BeamCode -> MakeUpper
* date: 24.09.2009
* version 1.2:	Assigne to same layer as beam was assigned to; set a coordSys to the planeprofile
* date: 05.10.2009
* version 1.3:	Change coordinate system of sheet
* date: 15.10.2009
* version 1.4:	Add material as extra option; assign to the right zone
* date: 25.11.2009
* version 1.5:	Assign to element instead of floor. Roudn thickness to 0 decimals
* version 1.6:	Change sizes when its in zone 5
*
*/


int arNColorZn[0];


arNColorZn.append(2);
String arSBmCodeZn1[0];														String arSMaterialZn1[0];
//arSBmCodeZn1.append("<Plaats hier de balkcode voor zone 1>");		arSMaterialZn1.append("<Plaats hier materiaal voor deze zone>");
//arSBmCodeZn1.append("<Plaats hier de balkcode voor zone 1>");		arSMaterialZn1.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(1);
String arSBmCodeZn2[0];														String arSMaterialZn2[0];
arSBmCodeZn2.append("OSB-3");		                                                      arSMaterialZn2.append("OSB-3");
//arSBmCodeZn2.append("<Plaats hier de balkcode voor zone 2>");		arSMaterialZn2.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(4);
String arSBmCodeZn3[0];														String arSMaterialZn3[0];
//arSBmCodeZn3.append("<Plaats hier de balkcode voor zone 3>");		arSMaterialZn3.append("<Plaats hier materiaal voor deze zone>");
//arSBmCodeZn3.append("<Plaats hier de balkcode voor zone 3>");		arSMaterialZn3.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(6);
String arSBmCodeZn4[0];														String arSMaterialZn4[0];
arSBmCodeZn4.append("TL");												arSMaterialZn4.append("TENGEL");
arSBmCodeZn4.append("TENGEL");											arSMaterialZn4.append("TENGEL");
//arSBmCodeZn4.append("<Plaats hier de balkcode voor zone 4>");		arSMaterialZn4.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(3);
String arSBmCodeZn5[0];														String arSMaterialZn5[0];
arSBmCodeZn5.append("PANLAT");		                                                      arSMaterialZn5.append("PANLAT");
//arSBmCodeZn5.append("<Plaats hier de balkcode voor zone 5>");		arSMaterialZn5.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(5);
String arSBmCodeZn6[0];														String arSMaterialZn6[0];
arSBmCodeZn6.append("SPANO");		                                                      arSMaterialZn6.append("Spano");
//arSBmCodeZn6.append("<Plaats hier de balkcode voor zone 6>");		arSMaterialZn6.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(8);
String arSBmCodeZn7[0];														String arSMaterialZn7[0];
//arSBmCodeZn7.append("<Plaats hier de balkcode voor zone 7>");		arSMaterialZn7.append("<Plaats hier materiaal voor deze zone>");
//arSBmCodeZn7.append("<Plaats hier de balkcode voor zone 7>");		arSMaterialZn7.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(9);
String arSBmCodeZn8[0];														String arSMaterialZn8[0];
//arSBmCodeZn8.append("<Plaats hier de balkcode voor zone 8>");		arSMaterialZn8.append("<Plaats hier materiaal voor deze zone>");
//arSBmCodeZn8.append("<Plaats hier de balkcode voor zone 8>");		arSMaterialZn8.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(10);
String arSBmCodeZn9[0];														String arSMaterialZn9[0];
//arSBmCodeZn9.append("<Plaats hier de balkcode voor zone 9>");		arSMaterialZn9.append("<Plaats hier materiaal voor deze zone>");
//arSBmCodeZn9.append("<Plaats hier de balkcode voor zone 9>");		arSMaterialZn9.append("<Plaats hier materiaal voor deze zone>");
//etc...

arNColorZn.append(7);
String arSBmCodeZn10[0];													String arSMaterialZn10[0];
arSBmCodeZn10.append("RUITER");											arSMaterialZn10.append("OSB-3");
arSBmCodeZn10.append("C_KANTSTUK");									arSMaterialZn10.append("Vuren");
//arSBmCodeZn10.append("<Plaats hier de balkcode voor zone 10>");		arSMaterialZn10.append("<Plaats hier materiaal voor deze zone>");
//etc...

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	//showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		String sBmCode = bm.name("beamCode").token(0);
		sBmCode.makeUpper();
		int nZoneIndex = 0;
		int nColor = -1;
		String sMaterial;

		if( arSBmCodeZn1.find(sBmCode) != -1 ){
			nColor = arNColorZn[0];
			nZoneIndex = 1;
			sMaterial = arSMaterialZn1[arSBmCodeZn1.find(sBmCode)];
		}
		else if( arSBmCodeZn2.find(sBmCode) != -1 ){
			nColor = arNColorZn[1];
			nZoneIndex = 2;
			sMaterial = arSMaterialZn2[arSBmCodeZn2.find(sBmCode)];
		}
		else if( arSBmCodeZn3.find(sBmCode) != -1 ){
			nColor = arNColorZn[2];
			nZoneIndex = 3;
			sMaterial = arSMaterialZn3[arSBmCodeZn3.find(sBmCode)];
		}
		else if( arSBmCodeZn4.find(sBmCode) != -1 ){
			nColor = arNColorZn[3];
			nZoneIndex = 4;
			sMaterial = arSMaterialZn4[arSBmCodeZn4.find(sBmCode)];
		}
		else if( arSBmCodeZn5.find(sBmCode) != -1 ){
			nColor = arNColorZn[4];
			nZoneIndex = 5;
			sMaterial = arSMaterialZn5[arSBmCodeZn5.find(sBmCode)];
		}
		else if( arSBmCodeZn6.find(sBmCode) != -1 ){
			nColor = arNColorZn[5];
			nZoneIndex = -1;
			sMaterial = arSMaterialZn6[arSBmCodeZn6.find(sBmCode)];
		}
		else if( arSBmCodeZn7.find(sBmCode) != -1 ){
			nColor = arNColorZn[6];
			nZoneIndex = -2;
			sMaterial = arSMaterialZn7[arSBmCodeZn7.find(sBmCode)];
		}
		else if( arSBmCodeZn8.find(sBmCode) != -1 ){
			nColor = arNColorZn[7];
			nZoneIndex = -3;
			sMaterial = arSMaterialZn8[arSBmCodeZn8.find(sBmCode)];
		}
		else if( arSBmCodeZn9.find(sBmCode) != -1 ){
			nColor = arNColorZn[8];
			nZoneIndex = -4;
			sMaterial = arSMaterialZn9[arSBmCodeZn9.find(sBmCode)];
		}
		else if( arSBmCodeZn10.find(sBmCode) != -1 ){
			nColor = arNColorZn[9];
			nZoneIndex = -5;
			sMaterial = arSMaterialZn10[arSBmCodeZn10.find(sBmCode)];
		}
		else{
			continue;
		}
		
		Body bd = bm.realBody();
		Sheet sh;
		
		CoordSys csBm = bm.coordSys();
		Vector3d vxBm = csBm.vecX();
		Vector3d vyBm = csBm.vecY();
		Vector3d vzBm = csBm.vecZ();
		
		Vector3d vxSh = vyBm;
		Vector3d vySh = vxBm;
		Vector3d vzSh = vzBm;
		
		//Vector3d vSlice = vyBm;
		if( bm.dD(vzSh) > bm.dD(vxSh) ){
			vxSh = vzBm;
			vzSh = vxSh.crossProduct(vySh);
//			vSlice = vzBm;
		}
		
		if( nZoneIndex == 5 ){
			vySh = vzBm;
			vzSh = vyBm;
			vxSh = vySh.crossProduct(vzSh);
		}
		
		PlaneProfile ppBm(CoordSys(csBm.ptOrg(), vxSh, vySh, vzSh));
		ppBm.unionWith(bd.getSlice( Plane(bm.ptCen(), vzSh) ));
		double dThickness = bm.dD(vzSh);
		dThickness = round(dThickness);
		
		sh.dbCreate( ppBm, dThickness, 0 );
		sh.assignToElementGroup(bm.element(), TRUE, nZoneIndex, 'Z');
//		sh.assignToLayer(bm.layerName());
		sh.setColor(nColor);
		sh.setLabel(bm.label());
		sh.setSubLabel(bm.subLabel());
		sh.setSubLabel2(bm.subLabel2());
		sh.setGrade(bm.grade());
		sh.setInformation(bm.information());
		sh.setModule(bm.module());
		sh.setName(bm.name());
		sh.setMaterial(sMaterial);
//		sh.setMaterial(bm.material());
		
		bm.dbErase();
	}
}	

eraseInstance();
















#End
#BeginThumbnail

















#End
