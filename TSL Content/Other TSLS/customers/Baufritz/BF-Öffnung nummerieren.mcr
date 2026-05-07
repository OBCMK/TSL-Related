#Version 7
#BeginDescription
Version 1.4    17.11.2006   th@hsbCAD.de
   - Vorschlagsindex für Bemassungsstil entfernt
Version 1.3    11.04.2005   th@hsbCAD.de
   - neue Option 'Nummer erzeugen' bietet die Möglichkeit die Öffnungen
     bei Bedarf nur zu beschriften
Version 1.2    11.01.2005   th@hsb-systems.de
   - Vorschau
Version 1.1    16.12.2004   th@hsb-systems.de
   - bugFix Eigenschaftsindex
Version 1.0    15.12.2004   th@hsb-systems.de
   - erzeugt die Nummerierung von Öffnungen
   - benötigt BF-Öffnungsbeschriftung





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");

	String sArNY[] = {T("No"), T("Yes")};

	PropString sPrefix(0,T("Pos") + ".", T("Prefix"));
	PropInt nStartPosNum(0,1,T("Start Number"));
	PropString sCreateNumber(3,sArNY, T("Create Number"),1);
	PropString sPostfix(1,"", T("Postfix"));
	PropString sDimStyle(2,_DimStyles,T("Dimstyle"));
	

// bOnInsert
	if(_bOnInsert){
	String sMsgTxt;
	sMsgTxt = T("Select Openings");	
	while (_Opening.length()<1) {//
   		PrEntity ssE(sMsgTxt,Opening());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 
				if (ents[i].bIsKindOf(Opening()))
					_Opening.append((Opening)ents[i]);	
    		}
    		else {// no proper selection
    			break; // out of infinite while
			}
    	}
   showDialog();
   return;
	}	


// declare standards
	Opening op[0];
	op = _Opening;
	Element el[0];
	if (op.length() < 1) return;

	CoordSys cs[0];
	Point3d pt0[0];
	Vector3d vx[0],vy[0],vz[0];

	for (int i = 0; i < op.length(); i++){
		el.append(op[i].element());
		cs.append(el[i].coordSys());
		Point3d ptOp[] = op[i].plShape().vertexPoints(TRUE);
		Point3d ptMid;
		ptMid.setToAverage(ptOp);
		ptMid.vis(i);
		pt0.append(ptMid);
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
	}


// declare tsl name
	String sScriptName= "BF-Öffnungsbeschriftung";
				
// set tsl props and posnums
	String sPosNum[0];
	for (int i = 0; i < op.length(); i++){
		// declare tsl props
		Vector3d vecUcsX =vx[i];
		Vector3d vecUcsY = vy[i];
		Vector3d vecUcsZ = vz[i];
		Beam lstBeams[0];
		Entity lstEntities[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstEntities.append(el[i]);
		lstEntities.append(op[i]);
		lstPoints.append(pt0[i]);

		if (sCreateNumber == sArNY[1]){
			int nPosNum = i + nStartPosNum;
			lstPropString.append(sPrefix + (String)nPosNum + sPostfix);
		}
		else
			lstPropString.append(sPrefix + " " + sPostfix);			
		lstPropString.append(sDimStyle);
		TslInst tsl;
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities,lstPoints,
					lstPropInt, lstPropDouble,lstPropString ); // create new instance
	}


//Display dp(-1);
//dp.draw("Pos. 1",_Pt0, _XW,_YW,0,1.5);
//dp.draw("920x800",_Pt0, _XW,_YW,0,-1.5);
eraseInstance();









#End
#BeginThumbnail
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
*!0`4`%`!0!__V0``
`



#End
