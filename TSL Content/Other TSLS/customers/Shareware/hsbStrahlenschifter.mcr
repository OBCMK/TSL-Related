#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   26.11.2009
/// property color and name added

/// This tsl rotates rafters to the given angle
/// 2 modes of insertion are provided
/// 1. Automatic selection requires roofplane(s) which have 2 rafters linked to a hiprafter. This mode only works for roofplanes
///    which have 2 rafters of this type and where the eave of the roofplane is horizontal and without any added or subtracted contour
///    at the eave. The rotation point is the center of the rotated beam.
/// 2. Single Mode. Allows the selection of the beam to be rotated as well as the rotation point.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <insert>
/// This tsl rotates rafters to the given angle
/// 2 modes of insertion are provided
/// 1. Automatic selection requires roofplane(s) which have 2 rafters linked to a hiprafter. This mode only works for roofplanes
///    which have 2 rafters of this type and where the eave of the roofplane is horizontal and without any added or subtracted contour
///    at the eave. The rotation point is the center of the rotated beam.
/// 2. Single Mode. Allows the selection of the beam to be rotated as well as the rotation point.
/// </insert>

/// <property name="Name" Lang=en>
/// Chnages the name of the beam, an empty string means the name of the entity will not change
///</property>

/// <property name="Color" Lang=en>
/// Changes the color of the beam, color '-2' will not change the color of the entity
///</property>

/// History
/// Version 1.1   th@hsbCAD.de   26.11.2009
/// property color and name added
/// Version 1.0   th@hsbCAD.de   25.11.2009
// basics and props
	U(1,"mm");
	double dEps =U(.1);
	PropDouble dAngle(0, 22.5, T("|Angle|"),_kAngle);
	
	String sArMode[] = {T("|Automatic|"),T("|Single Selection|") };
	PropString sMode(0, sArMode, T("|Insert Mode|"));	

	PropString sName(1, "", T("|Name|"));	
	sName.setDescription(T("|Empty string means the name of the entity will not change|"));	
	PropInt nColor(0, -2, T("|Color|"));	
	nColor.setDescription(T("|Color '-2' will not change the color of the entity|"));
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		int nMode = sArMode.find(sMode);
		
	// auto mode
		if (nMode==0)
		{	
		// get the roofplane	
			PrEntity  ssE(T("|Select Roofplane(s)|"),ERoofPlane());
			if (ssE.go())
				_Entity.append(ssE.set());
		}
		else if (nMode==1)
		{	
			ERoofPlane erp= getERoofPlane();
			_Entity.append(erp);
			_Beam.append(getBeam());
			_Pt0=getPoint();
		}
		return;
	}

// Mode detection
	int nMode = sArMode.find(sMode);

// Auto Mode_____________________________________________________________
if(nMode==0)
{
// get roofplane and its beams
	for (int i=0; i<_Entity.length(); i++)
	{
		ERoofPlane erp=(ERoofPlane)_Entity[i];
		Vector3d vxErp,vyErp,vzErp;
		Point3d ptOrg = erp.coordSys().ptOrg();
		vxErp = erp.coordSys().vecX();
		vyErp = erp.coordSys().vecY();
		vzErp = erp.coordSys().vecZ();
		
		// collect and order the vertices
		Point3d pt[] = erp.plEnvelope().vertexPoints(true);
		// assume the two lowest are the extremes at the eave
		pt = Line(_PtW,_ZW).orderPoints(pt);
		if (pt.length()>1)
		{
			pt.setLength(2);
			pt = Line(_PtW,erp.coordSys().vecX()).orderPoints(pt);
			pt[0].vis(1);
			pt[1].vis(3);	
			// get all roofplane rafters and get closests
			Beam bmErp[] = erp.beam();
			Beam bmRafter[0];
			
			// collect the beams from the erp beam collection if no user selection set is found
			if (_Beam.length()<1)
				for (int b=0; b<bmErp.length(); b++)
					if (bmErp[b].type() == _kRafter && (_Beam.length()<1 || _Beam.find(bmErp[b])>-1))
						bmRafter.append(bmErp[b]);
			bmRafter = erp.coordSys().vecY().filterBeamsParallel(bmRafter);
			
			// loop points
			int nSide =-1;
			for (int p=0; p<pt.length(); p++)
			{
				Beam bm;
				double d= U(100000);
				for (int b=0; b<bmRafter.length(); b++)
				{
					double d2 = abs(vxErp.dotProduct(pt[p]-bmRafter[b].ptCen()));
					if(d2<d)
					{
						d=d2;
						bm=bmRafter[b];		
					}
				}
				
				// the beam should be selected
				// test for schifter
				AnalysedTool tools[] = bm.analysedTools(2);
		AnalysedCut cuts[] = AnalysedCut().filterToolsOfToolType(tools, _kACCompound);
		for (int c=0; c<cuts.length(); c++)
		{
			// validated
			if (cuts[c].normal().dotProduct(vyErp)>0)
			{
				bm.realBody().vis(p);
				cuts[0].normal().vis(cuts[0].ptOrg(),2);
				
				// do it here
				double thisAngle = nSide*dAngle;
				Point3d ptRef = Line(pt[p],vxErp).intersect(Plane(bm.ptCen(),bm.vecD(vxErp)),0);//nSide*.5*bm.dD(vxErp)
				
				// rotate by world
				CoordSys cs;
				cs.setToRotation(thisAngle ,_ZW,ptRef );
				bm.transformBy(cs);
				
							// the vectors
				Vector3d vx,vy,vz;
				vx = bm.vecX();
				if (vx.dotProduct(_ZW)<0)
					vx*-1;
				vz = bm.vecD(vzErp);
				vy = vx.crossProduct(-vz);
				vx.vis(ptRef ,1);	
				
				// the normalized to plane vec
				Vector3d vxN, vyN, vzN;
				vxN = vx.crossProduct(vzErp).crossProduct(-vzErp); vxN.normalize();
				vyN = vy;
				vzN = vxN.crossProduct(vyN);
			
				vxN.vis(ptRef ,2);
				vyN.vis(ptRef ,3);	
				vzN.vis(ptRef ,150);		
				
			// transform to erp
				double dAngle2 = vx.angleTo(vxN);
				cs.setToRotation(dAngle2,vyN,ptRef );	
				bm.transformBy(cs);

			// transform vertical if rotation point is not on upper edge
				Point3d ptEave =bm.ptCen()-.5*vyN*bm.dD(vyN)+.5*vzN*bm.dD(vzN);
				Plane pnVertical(ptRef, erp.coordSys().vecY().crossProduct(_ZW).crossProduct(-_ZW));
				ptEave = Line(ptEave,bm.vecX()).intersect(pnVertical,0);
				Point3d ptClosest = erp.plEnvelope().closestPointTo(ptEave);
				ptClosest.vis(1);
				double dMove = abs(_ZW.dotProduct(ptEave-ptClosest));
				bm.transformBy(_ZW*dMove);
				ptEave.vis(2);

			
			// add cut
				Cut ct(ptRef ,vzErp);
				bm.addToolStatic(ct,0);
	
			// add name and color
				if (sName !="") bm.setName(sName);
				if (nColor>-2) bm.setColor(nColor);
				
				break;// the cuts	
			}//end analysed cut validtaed			
					}// next c cut	
					nSide*=-1;			
			}	// next p
		}// end if enough points
	}// next i roofplane
}
else if (nMode==1)
{
	// get plate and roofplane
		ERoofPlane erp;
		for (int i=0; i<_Entity.length(); i++)
		{
			if (_Entity[i].bIsKindOf(ERoofPlane()))
			{
				erp=(ERoofPlane)_Entity[i];
				break;
			}
		}
		
	// validate
		if (!erp.bIsValid() || _Beam.length()<0)
		{
			eraseInstance();
			return;	
		}	
		
		Beam bm = _Beam[0];		
		
	// rotate by world
		CoordSys cs;
		cs.setToRotation(dAngle,_ZW,_Pt0);
		bm.transformBy(cs);
	
		
	// the vectors
		Vector3d vzErp = erp.coordSys().vecZ();
		Vector3d vx,vy,vz;
		vx = bm.vecX();
		if (vx.dotProduct(_ZW)<0)
			vx*-1;
		vz = bm.vecD(vzErp);
		vy = vx.crossProduct(-vz);
		vx.vis(_Pt0,1);	
		
		// the normalized to plane vec
		Vector3d vxN, vyN, vzN;
		vxN = vx.crossProduct(vzErp).crossProduct(-vzErp); vxN.normalize();
		vyN = vy;
		vzN = vxN.crossProduct(vyN);
	
		vxN.vis(_Pt0,2);
		vyN.vis(_Pt0,3);	
		vzN.vis(_Pt0,150);		
		
	// transform to erp
		double dAngle2 = vx.angleTo(vxN);
		cs.setToRotation(dAngle2,vyN,_Pt0);	
		bm.transformBy(cs);
	
	// transform vertical if rotation point is not on upper edge
		Point3d ptEave =bm.ptCen()-.5*vyN*bm.dD(vyN)+.5*vzN*bm.dD(vzN);
		Plane pnVertical(_Pt0, erp.coordSys().vecY().crossProduct(_ZW).crossProduct(-_ZW));
		ptEave = Line(ptEave,bm.vecX()).intersect(pnVertical,0);
		Point3d ptClosest = erp.plEnvelope().closestPointTo(ptEave);
		ptClosest.vis(1);
		double dMove = abs(_ZW.dotProduct(ptEave-ptClosest));
		bm.transformBy(_ZW*dMove);
		ptEave.vis(2);
	
	// add cut
		Cut ct(_Pt0,vzErp);
		bm.addToolStatic(ct,0);	
	
	// add name and color
		if (sName !="") bm.setName(sName);
		if (nColor>-2) bm.setColor(nColor);
}
	eraseInstance();	
	return;

	
#End
#BeginThumbnail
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
M?_7%_P#T$UZM%\!KY7_?>-'=<=$TQ%.?J7-0:M\!M2?2YTT_Q2)KI@%2.ZME
MCC8$@-EEW$<9Z#KCZU'LY)EJ4'%OFL^VO^5OQ/4?`G_)//#7_8*M?_12UT%>
M:^$/`_B[0_#-E:?\)G<P.8D9[:>U2X^SML4&)6+'Y5Q@`<>G6MW_`(1_Q?\`
M]#Q_Y28O\:U<Y)_"_P`/\QQPM*23=:*^4_T@SK:*Y+_A'_%__0\?^4F+_&C_
M`(1_Q?\`]#Q_Y28O\:7M)?RO\/\`,KZI1_Y_P^Z?_P`@=;17)?\`"/\`B_\`
MZ'C_`,I,7^-'_"/^+_\`H>/_`"DQ?XT>TE_*_P`/\P^J4?\`G_#[I_\`R!UM
M%<E_PC_B_P#Z'C_RDQ?XT4>TE_*_P_S#ZI1_Y_P^Z?\`\@=;1116IPA1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
/`%%%%`!1110`4444`?_9
`

#End
