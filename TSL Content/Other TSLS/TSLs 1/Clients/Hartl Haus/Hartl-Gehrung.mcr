#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################

// on insert
	if (_bOnInsert){
		// selection of element		
		PrEntity ssEl(T("Select Element"), ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();
		if (el.length() > 1)
		{
			_Element.append(el[0]);
			_Element.append(el[1]);
		}
		else
		{
			eraseInstance();
			return;
		}
		return;
	}
// end on insert____________________________________________________________________________________--

// declare standards
	if (_Element.length() != 2)
	{
		eraseInstance();
		return;
	}
	

	
// declare standards		
	Element el[0];
	Point3d ptOrg[0];
	Vector3d vx[0],vy[0],vz[0];
	PLine plOL[0];
	Point3d ptMid[2];
	for (int i = 0; i < _Element.length();i++)
	{
		el.append(_Element[i]);
		vx.append(el[i].vecX());	
		vy.append(el[i].vecY());
		vz.append(el[i].vecZ());	
		ptOrg.append(el[i].ptOrg());	
		assignToElementGroup(el[i], FALSE,0, 'E');	
		plOL.append(el[i].plOutlineWall());
		plOL[i].vis(i);
		ptMid[i].setToAverage(plOL[i].vertexPoints(TRUE));
		ptMid[i].vis(i);		
	}
	
// parallel walls not valid
	if (vx[0].isParallelTo(vx[1]))
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("Elements may not be parallel") + "\n" + 
		T("Tool will be deleted") + "\n" +
		"*****************************************************************");
		eraseInstance();
		return;
	}	
	
// detect intersection
	_Pt0 = Line(ptMid[0], vx[0]).intersect(Plane(ptMid[1],vz[1]),0);		
	
// connecting vectors
	Vector3d  vxC[0];
	vxC.append(_Pt0 - ptMid[0]); 	vxC[0].normalize();	vxC[0].vis(ptMid[0],0);
	vxC.append(_Pt0 - ptMid[1]); 	vxC[1].normalize();	vxC[1].vis(ptMid[1],1);	

// check if mitred
	Point3d pt0[] = plOL[0].vertexPoints(TRUE);
	Point3d pt1[] = plOL[1].vertexPoints(TRUE);
	Point3d ptC0[0];// points of 0 on 1
	for (int p = 0; p < pt0.length(); p++)
		if (plOL[1].isOn(pt0[p]))
			ptC0.append(pt0[p]);
	Point3d ptC1[0];// points of 1 on 0
	for (int p = 0; p < pt1.length(); p++)
		if (plOL[0].isOn(pt1[p]))
			ptC1.append(pt1[p]);	
	
	if (ptC0.length() != 2 || ptC1.length() != 2)
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("Incorrect user input.") + "\n" + 
		T("Elements must have a mitred wall corner") + "\n" + 
		T("Tool will be deleted") + "\n" +
		"*****************************************************************");
		eraseInstance();
		return;
	}

// declare mitre vec
	Vector3d  vzM = vxC[0] + vxC[1]; 		vzM .normalize();	vzM .vis(_Pt0,150);	
	Vector3d  vxM[0];
	vxM.append(vzM.crossProduct(vxC[0].crossProduct(vzM)));	vxM[0].vis(_Pt0,0);
	vxM.append(vzM.crossProduct(vxC[1].crossProduct(vzM)));	vxM[1].vis(_Pt0,1);
	
// get ref point
	Point3d ptM[0];
	Line ln(ptOrg[0], vx[0]);
	ptM.append(ln.intersect(Plane(_Pt0,vxM[0]),0));	
	ln.transformBy(-vz[0] * el[0].dBeamWidth());
	ptM.append(ln.intersect(Plane(_Pt0,vxM[0]),0));	
	ptM = Line(_Pt0, -vzM).orderPoints(ptM);
	ptM[0].vis(6);	

// display angle
	double dAngle = vxC[0].angleTo(vxC[1]);
	String sAngle;
	sAngle.formatUnit(dAngle-90,2,0);
	sAngle = sAngle + "°";
	Display dp(-1);
	dp.draw(sAngle, ptM[1] - vzM * U(100), _XW,_YW,0,0, _kDeviceX);
	


// onDbCreated
	if (!_bOnDbCreated && !_bOnElementConstructed)
		return;
	
	for (int i = 0; i < el.length();i++)
	{
		// collect beams
		Beam bm[] = el[i].beam();
		Beam bmV[0], bmRail[0];
		
		// filter railings
		Body bd(ptM[0], ptM[0] + vy[i] * U(20000), U(10));
		Point3d ptGrav[0];
		for (int b = 0; b < bm.length();b++)
		{
			
			if (!bm[b].vecX().isParallelTo(vy[i]) && bm[b].envelopeBody().hasIntersection(bd))
			{
				Body bdTmp = bd;
				bdTmp.intersectWith(bm[b].envelopeBody());
				ptGrav.append(bdTmp.ptCen());
				bmRail.append(bm[b]);
			}
		}
		
		// sort railings
		for (int k = 0; k < ptGrav.length(); k++)
		{
			for (int j = 0; j < ptGrav.length()-1; j++)
			{
				if (ptGrav[j].Z()>ptGrav[j+1].Z())
				{
					Point3d ptTmp= ptGrav[j];
					ptGrav[j] = ptGrav[j+1];
					ptGrav[j+1] = ptTmp;
				
					Beam bmTmp= bmRail[j];
					bmRail[j] = bmRail[j+1];
					bmRail[j+1] = bmTmp;
				}
			}
		}	

		bmV = (-vxC[i]).filterBeamsPerpendicularSort(bm);	
		if (bmV.length() > 0)
		{
			if (bmV[0].name() != "Winkelstab")
			{
				int nSide = 1;
				if (vz[i].dotProduct(vzM) > 0 && vxC[i].isParallelTo(vx[i]))
					nSide = -1;
				
				// move standard beam	
				double dOff = el[i].dBeamHeight() + 0.5 * bmV[0].dD(vx[i]) - vxC[i].dotProduct(ptM[0]-bmV[0].ptCen());
				bmV[0].transformBy(-vxC[i] * dOff);
			
				// create fillet
				Beam bmM;
				bmM.dbCreate(ptM[0], vy[0],vxC[i], vz[i], U(300),el[i].dBeamHeight(),el[0].dBeamWidth(),1,-1,nSide );
				bmM.setColor(1);
				bmM.setName("Winkelstab");
				bmM.assignToElementGroup(el[i],TRUE,0,'Z');
				Cut ct(_Pt0,vxM[i]);
				bmM.addToolStatic(ct,0);	
			
				// stretch dynamic if railing could be found and add mitre
				if (bmRail.length()>1)
				{
					bmM.stretchDynamicTo(bmRail[0]);
					bmM.stretchDynamicTo(bmRail[bmRail.length()-1]);	
				
					bmRail[0].addToolStatic(ct,0);
					bmRail[bmRail.length()-1].addToolStatic(ct,0);
				}
			}
		}// endif vertical beams found
		
		
		Sheet sh[] = el[i].sheet();
		Cut ct(_Pt0,vxM[i]);
		for (int s = 0; s < sh.length();s++)
			sh[s].addToolStatic(ct,0);
	}// next i
	
	
	



#End
#BeginThumbnail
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
!V0``
`
#End
