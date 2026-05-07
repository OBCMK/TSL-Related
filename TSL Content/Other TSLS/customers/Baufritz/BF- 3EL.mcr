#Version 7
#BeginDescription
Version 1.1    15.09.2004    th@hsb-systems.de
   - Verbindungen zwischen 2-1 oder 1-2 Elementen möglich
   - Dialog nur bei 2-1
   - verdeckte Visualisierung nur bei 2-1 über eine Linie am Stoß auf Element 0
   - Konstruktion muss berechnet sein, nach einer Neuberchnung muss das TSL neu eingefügt werden
Version 1.0    14.09.2004    th@hsb-systems.de
   - erzeugt Verbindung zwischen 3 Elementen


**************
How to use.
**************
This TSL requires 3 elements, 2 must be coplanar the third must be codirectional to
on of the others.
Selection may be done by cross selecting or in any other mode.

It will copy the T-connection beam of the 2 elements to the third element.
In case of a 2vs1 connection it will stay in the drawing and will cut the botomm
and top plate of the element with the same offset as element 0. Visualization is hidden
on the outline of element 0 by a short cyan line closed to the connection.
Otherwise the tsl will remove itself after execution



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
*  Copyright (C) 2004 by
*  Thorsten Huck hsb SYSTEMS gmbh
*
*  The program may be used and/or copied only with the written
*  permission from hsb SYSTEMS gmbh, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*/
U(1,"mm");
PropDouble dBmOffset(0,0,T("Beam offset from outline"));
PropDouble dShOffset(1,0,T("Sheet offset from outline"));

// bOnInsert
	if(_bOnInsert){
		String sMsgTxt;
		int nDone = FALSE;
		while (!nDone) {
			
			sMsgTxt = "\n" + T("select 3 elements");	
   			PrEntity ssE(sMsgTxt,Element());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) {
					if (ents[i].typeName()  == "AecDbWall"){
						_Element.append( (Element)ents[i]);
						nDone=TRUE;
					}
				}
			}
    		else // no proper selection
    			break; // out of infinite while
		}
//	}// end if bOnInsert	


// declare standards
	Element el[0];
	el = _Element;
	if (el.length() != 3) {
		reportMessage("\n" + scriptName() + " " + T("requires 3 elements."));
		eraseInstance();
		return;
	}

	CoordSys cs[0];
	Point3d pt0[0];
	Vector3d vx[0],vy[0],vz[0];

	for(int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		pt0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}
	_Pt0 = pt0[0];

// sort elements to Z-level
	for(int i = 0; i < el.length(); i++)
		for(int j = 0; j < el.length()-1; j++){
			double dist1 = pt0[j].Z();
			double dist2 = pt0[j+1].Z();
			if (pt0[j].Z() > pt0[j+1].Z()){
				el.swap(j, j+1);
				cs.swap(j, j+1);
				pt0.swap(j, j+1);
				vx.swap(j, j+1);
				vy.swap(j, j+1);
				vz.swap(j, j+1);
			}
		}

// count levels
	int nLevel = 1;
	for(int i = 0; i < el.length()-1; i++)
		if (pt0[i].Z() != pt0[i+1].Z())
			nLevel++;
	//stop execution if more than 2 levels or only one level found
	if (nLevel != 2){
		reportMessage("\n" + scriptName() + ": " + T("The selected elements must have 2 different Z-levels"));
		eraseInstance();
		return;
	}	

// collect outlines
	PLine plOL[0];
	for(int i = 0; i < el.length(); i++){
		plOL.append(el[i].plOutlineWall());
	}

// find |_element and -_element on level 1
	Point3d ptCom0[0], ptCom1[0], ptCom2[0];
	Point3d ptPl[0];
	
	// collect points from 0 on 1
	ptPl = plOL[0].vertexPoints(TRUE);
	for(int i = 0; i < ptPl.length(); i++)
		if (plOL[1].isOn(ptPl[i]))
			ptCom0.append(ptPl[i]);

	// collect points from 1 on 0
	ptPl = plOL[1].vertexPoints(TRUE);
	for(int i = 0; i < ptPl.length(); i++)
		if (plOL[0].isOn(ptPl[i]))
			ptCom1.append(ptPl[i]);


	//determine the indices to standard hsb T-connection syntax
	if (ptCom0.length() == 2)
		//index 0 is element 0 since 2 outline points of el0 are on el1
		;
	if (ptCom1.length() == 2){
		//index 1 is element 0
		//since 2 outline points of el1 are on el0 the indices must be swaped
		el.swap(0,1);
		cs.swap(0,1);
		pt0.swap(0,1);
		vx.swap(0,1);
		vy.swap(0,1);
		vz.swap(0,1);
		plOL.swap(0,1);
		Point3d ptTemp[0];
		ptTemp = ptCom1;
		ptCom1 = ptCom0;
		ptCom0 = ptTemp;
		// from now on el0 is always the | and el1 is the -
		// ptCom0 are always the points at the connection
	}
	if (ptCom0.length() < 2 && ptCom1.length() < 2){
		// not a valid connection
		reportMessage("\n" + scriptName() + ": " + T("The elements do not intersect correctly"));
		eraseInstance();
		return;
	}			

	// now check the third element
	// collect points from 2 on 0	or 1
		int b2vs1 = FALSE;// 2 elements vs 1 element
		double dZOffset = vy[0].dotProduct(pt0[0] - pt0[2]);
		ptPl = plOL[2].vertexPoints(TRUE);

	// check if the connection does 2 elements vs 1 or 1 element vs 2
	if (vz[0].isParallelTo(vz[2])){ // on 1
		b2vs1 = TRUE;
		for(int i = 0; i < ptPl.length(); i++)
			if (plOL[1].isOn(ptPl[i] + vy[0] * dZOffset))
				ptCom2.append(ptPl[i]);
		}
	else if (vz[1].isParallelTo(vz[2])) // on 0
		for(int i = 0; i < ptPl.length(); i++){
			if (plOL[0].isOn(ptPl[i] + vy[0] * dZOffset))
				ptCom2.append(ptPl[i]);
		}
	else{
		reportMessage("\n" + scriptName() + ": " + T("The elements do not allign correctly"));
		eraseInstance();
		return;
	}	


// find T-Beam of relevant element
	// find vector towards connection
		Vector3d vT;
		Point3d ptT;
		ptT.setToAverage(plOL[0].vertexPoints(TRUE));
		ptT = ptT - vz[0] * vz[0].dotProduct(ptT - ptCom0[0]);
		vT = ptCom0[0] - ptT;
		vT.normalize();
		vT.vis(ptT,6);


	
	// the beam to be copied is dependent from the connection type
		Beam bmT;
		Beam bm[0];
		if (b2vs1)
			bm = el[0].beam();
		else
			bm = el[1].beam();
		if (bm.length() < 0)
			return;


	// 2 elements vs. 1 element
	if (b2vs1){			
		bm = (-vT).filterBeamsPerpendicularSort(bm);
		bmT = bm[0];
		// set the offset from beam to outline
			dBmOffset.set(vT.dotProduct(ptCom0[0] - (bmT.ptCen() + vT * bmT.dD(vT) * 0.5)));

		// determine sheet offset by using the extreme dimpoints
			Sheet sh[0];
			sh = el[0].sheet();
			Point3d ptShExtreme[0];
			DimLine dimLn0(ptCom0[0], vT, vy[0]);
			ptShExtreme.append(dimLn0.collectDimPoints(sh,_kLeftAndRight));
			ptShExtreme = Line(ptCom0[0], -vT).orderPoints(ptShExtreme);
			dShOffset.set(vT.dotProduct(ptCom0[0] - ptShExtreme[0]));
	}

	// 1 element vs. 2 elements
	else{
		for (int i = 0; i < bm.length(); i++){
			// find the intersecting beam in element 1
			LineBeamIntersect lbi((ptCom0[0] + ptCom0[1])/2 + vy[0] * U(300), vT, bm[i]); 
				if ( lbi.nNumPoints() > 0 && lbi.bHasContact()){
					bmT = bm[i];
					continue;
				}
		}
	}	



// find bottom and top plate of third element
	Beam bm2[0];
	bm2 = el[2].beam();
	if (bm2.length() < 0) return;

	Beam bmTopBot[0];
	bmTopBot = bm2;

	// delete old T beam dependent from connection type
	if (b2vs1){
		bm2 = (-vT).filterBeamsPerpendicularSort(bm2);
		bm2[0].dbErase();
	}
	
	// get only horizontal beams
	bmTopBot = vy[0].filterBeamsPerpendicularSort(bmTopBot);	


// copy and move beam to element 2
	Beam bmT2;
	bmT2 = bmT.dbCopy();
	bmT2.transformBy(-vy[0] * dZOffset);
	bmT2.stretchDynamicTo(bmTopBot[0]);
	bmT2.stretchDynamicTo(bmTopBot[bmTopBot.length()-1]);
	bmT2.assignToElementGroup(el[2],TRUE,0,'Z');

// set map for normal execution
	if (b2vs1){
		_Map.setEntity("bmBot", bmTopBot[0]);
		_Map.setEntity("bmTop", bmTopBot[bmTopBot.length()-1]);
		_Map.setVector3d("vT",vT);	
		_Map.setPoint3d("ptT",ptCom0[0]);	
		_Map.setEntity("el2", el[2]);
		showDialog();
	}
	
}// end if bOnInsert_____________________________________________________________________________________	


	// it is a 2vs1 connection
	if (_Map.hasEntity("bmBot") && _Map.hasEntity("bmTop")&& _Map.hasVector3d("vT")){
		Entity ent;
		ent = _Map.getEntity("bmBot");
		Beam bmBot = (Beam)ent;
		ent = _Map.getEntity("bmTop");
		Beam bmTop = (Beam)ent;
		Vector3d vT = _Map.getVector3d("vT");
		Point3d ptT = _Map.getPoint3d("ptT");
		Cut ctBm(ptT - vT * U(23), vT);
		bmBot.addTool(ctBm,1);
		bmTop.addTool(ctBm,1);
		if (_Map.hasEntity("el2")){
			ent = _Map.getEntity("el2");
			Element el2 = (Element)ent;
			Sheet sh[0];
			sh = el2.sheet();
			Cut ctSh(ptT - vT * U(3), vT);
			for (int i = 0; i < sh.length(); i++)
				sh[i].addTool(ctSh);
		}
	
		// the tsl needs to be displayed quite hidden, since the values will usualy not change
		Display dp(4);
		_Pt0 = ptT;
		PLine pl0(ptT, ptT - vT * U(200));
		dp.draw(pl0);
	}
	//it is 1 vs 2 connection, no further action needed
	else
		;//eraseInstance();
	


// display for thumbnail creation
	if(_bOnDebug){
		Display dpDebug(-1);
		
		Beam bm[0];
		Sheet shDebug[0];
		for (int j = 0; j < 3; j++){
			bm = _Element[j].beam();
			shDebug = _Element[j].sheet(-1);
			dpDebug.color(32);
			if (j==2) dpDebug.color(1);
			for (int i = 0; i < bm.length(); i++)	
				dpDebug.draw(bm[i].realBody());
			dpDebug.color(40);
			for (int i = 0; i < shDebug.length(); i++)	
				dpDebug.draw(shDebug[i].realBody());
		}
	}


#End
#BeginThumbnail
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
/*`"@`H`*`"@`H`*`/__9
`


#End
