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
U(1,"mm");

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

/*
nur zone 3: A H J P W Y 
nur zone 1: N O 
nur zone 1 und 6: D F T
*/

// find stud locations
	Beam bm[0], bmV[0];
	bm = el.beam();
	bmV = vx.filterBeamsPerpendicularSort(bm);
	Point3d ptBm[0];
	for (int i = 0; i < bmV .length(); i++)	{
		if (bmV[i].name("hsbId") == "114")
			ptBm.append(bmV[i].ptCen());
	}


// collect sheets of zones
	Sheet sh1[0], sh2[0], sh3[0], sh4[0], sh5[0], sh6[0], sh7[0], sh8[0], sh9[0], sh10[0];
	sh1 = el.sheet(1);
	sh2 = el.sheet(2);
	sh3 = el.sheet(3);
	sh4 = el.sheet(4);
	sh5 = el.sheet(5);
	sh6 = el.sheet(6);
	sh7 = el.sheet(7);
	sh8 = el.sheet(8);
	sh9 = el.sheet(9);
	sh10 = el.sheet(10);

// sort sheets
	Sheet shTmp;
	for (int i = 0; i < sh1.length(); i++){
		for (int j = 0; j < sh1.length()-1; j++){
			if (vx.dotProduct(p0 - sh1[j].ptCen()) < 
				 vx.dotProduct(p0 - sh1[j+1].ptCen())){
				shTmp = sh1[j];
				sh1[j] = sh1[j+1];
				sh1[j+1] = shTmp; 
			}
		}
	}	
// find sheeting gaps
	Point3d ptSh[0];
	for (int i = 0; i < sh1.length(); i++)		
		ptSh.append(sh1[i].envelopeBody().extremeVertices(vx));

	Point3d ptGap[0];
	ptGap.append(ptSh[0]);
	for (int i = 1; i < ptSh.length()-1; i++){
		ptGap.append((ptSh[i] + ptSh[i+1])/2);
		i++;
	}
	ptGap.append(ptSh[ptSh.length()-1]);

	for (int i = 0; i < ptGap.length(); i++)
		ptGap[i].vis(i);

// compare stud location and sheeting gap -> collect split points
	Point3d ptSplit[0];
	for (int i = 0; i < ptBm.length(); i++)	{
		for (int j = 0; j < ptGap.length()-1; j++){
			if (vx.dotProduct(ptGap[j] - p0) < vx.dotProduct(ptBm[i] - p0) &&
				 vx.dotProduct(ptGap[j+1] - p0) > vx.dotProduct(ptBm[i] - p0))
				ptSplit.append(ptBm[i]);
		}	
	}



 
#End
#BeginThumbnail

#End
