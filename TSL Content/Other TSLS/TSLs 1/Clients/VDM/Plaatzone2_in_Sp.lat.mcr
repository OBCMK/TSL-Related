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
	if( insertCycleCount() > 1 ){eraseInstance(); return;}
	PrEntity ssE(T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		Element arEl[] = ssE.elementSet();
		for( int i=0;i<arEl.length();i++ ){
			ElementWallSF el = (ElementWallSF)arEl[i];
			if( el.bIsValid() ){
				_Element.append(el);
			}
		}
	}
	return;
}

if( _Element.length() == 0 ){eraseInstance();return;}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Sheet arSh[] = el.sheet();
	for( int i=0;i<arSh.length();i++ ){
		Sheet sh = arSh[i];
		if( sh.myZoneIndex() == 2){ 							 // hier kun je de zone veranderen,   -1 = zone 6 -2 = zone 7   1 = 1  2= 2   etc  //
			Body bdSh = sh.realBody();
			CoordSys csSh = sh.coordSys();
			String sMaterial = sh.material();

			double arDSh[] = {
				bdSh.lengthInDirection(csSh.vecX()),
				bdSh.lengthInDirection(csSh.vecY()),
				bdSh.lengthInDirection(csSh.vecZ())
			};
			Vector3d arVBm[] = {
				csSh.vecX(),
				csSh.vecY(),
				csSh.vecZ()
			};			
			
			//sort
			//order entities
			double dSort;
			Vector3d vSort;
			for(int s1=1;s1<arDSh.length();s1++){
				int s11 = s1;
				for(int s2=s1-1;s2>=0;s2--){
					if( arDSh[s11] > arDSh[s2] ){
						dSort = arDSh[s2];			arDSh[s2] = arDSh[s11];		arDSh[s11] = dSort;
						vSort= arVBm[s2];			arVBm[s2] = arVBm[s11];		arVBm[s11] = vSort;
						s11=s2;
					}
				}
			}
			
			Vector3d vxBm = arVBm[0];
			Vector3d vyBm = arVBm[2];
			Vector3d vzBm = arVBm[1];
			
			double dxBm = bdSh.lengthInDirection(vxBm);
			double dyBm = bdSh.lengthInDirection(vyBm);
			double dzBm = bdSh.lengthInDirection(vzBm);
			
			Beam bm;
			bm.dbCreate(bdSh.ptCen(), vxBm, vyBm, vzBm, dxBm, dyBm, dzBm);
			bm.setColor(sh.color());
			bm.setName("Sp.lat");
			bm.setBeamCode("Sp.lat;Sp.lat;;");
			bm.setMaterial(sMaterial);
			bm.assignToElementGroup(el, TRUE,2,'Z');		

			sh.dbErase();
		}
	}
}

eraseInstance();








#End
#BeginThumbnail

#End
