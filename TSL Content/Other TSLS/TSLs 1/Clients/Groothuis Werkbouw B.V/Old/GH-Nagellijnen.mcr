#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//Units
	Unit(1,"mm");

//Props and basics
	int arNZone[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,arNZone, T("Sheet Zone"),5);
	PropInt nToolingIndex(1, 1, T("Nailing Tool index"));
	//PropDouble dSpacingTop(0, U(100),T("Top Plate Spacing"));
	//PropDouble dSpacingBottom(1, U(100),T("Bottom Plate Spacing"));
	//PropDouble dSpacingHeader(2, U(100),T("Header Spacing"));
	//PropDouble dSpacingTransom(3, U(100),T("Transom Spacing"));
	//PropDouble dSpacingSill(4, U(100),T("Sill Spacing (Window Rail)"));
	
	PropDouble dSpacingStud(0, U(100),T("Spacing"));
	//PropDouble dSpacingKingStud(6,U(100),T("King Studs"));
	//PropDouble dSpacingSuporrting (7, U(100),T("Supporting Beams Spacing"));
	//PropDouble dSpacingStudLeft (8,U(100),T("Studs on Left End of Panel Spacing"));
	//PropDouble dSpacingStudRight (9,U(100),T("Studs on Right End of Panel Spacing"));
	//PropDouble dSpacingJacksU (10, U(100),T("Jacks Under Opening Spacing"));
	//PropDouble dSpacingJacksO (11, U(100),T("Jacks Over Opening Spacing"));
	//PropDouble dSpacingAngl (12, U(100),T("Top Angled Beams"));
	
	PropDouble dDistEdge (1, U(20),T("Distance from sheeting edge"));
		
		
if( _bOnInsert ){
	showDialogOnce("_Default");
	_Element.append(getElement(T("Select an element")));
	
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

Element el = _Element[0];
	_Pt0=el.ptOrg();


TslInst tsli[]=el.tslInst();
	
	//Deleting the existing naillines
	NailLine nl [] = el.nailLine();
	if(nl.length()>0)
	{
		for(int i =0;i<nl.length();i++)
		nl[i].dbErase();
	}
	
	for (int i=0; i<tsli.length(); i++)
	{
		if ( tsli[i].bIsKindOf(TslInst()) ) 
		{
			if (tsli[i].scriptName()=="hsbNailline" && tsli[i].handle() != _ThisInst.handle())
			{
				tsli[i].dbErase();
			} 
		}
	}


//Preparing for cloning tsl
	TslInst tsl;
	String sScriptName = "hsbNailline"; // name of the script for NialLines
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];		
	Entity lstEnts[1];
	lstEnts.setLength(0);
	lstEnts.append(el);
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

//Parameters for clone tsl		
	lstPropInt.setLength(0);
	lstPropString.setLength(0);
	lstPropInt.append (nZoneIndex);//Zone for cloned tsl
	lstPropInt.append (nToolingIndex);//Tooling index for cloned tsl

	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();

	Beam arBm[] = el.beam();

		
	Sheet arSh[] = el.sheet(nZoneIndex);

	//Beam arBmHor[] = vy.filterBeamsPerpendicularSort(el.beam());
	Beam arBmVer[] = vx.filterBeamsPerpendicularSort(el.beam());

	_Pt0 = el.ptOrg();
	double dZone0W = el.zone(0).dH();
	Plane plOrg (el.ptOrg(), vz);
	
	//double dGenSpacing =dSpacingAngl;
	double dGenSpacing =0;
	
	for(int i = 0; i < arSh.length(); i++)
	{
		PlaneProfile ppSh (arSh[i].plEnvelope());
		//ppSh.vis();
	
		for(int j = 0; j < arBmVer.length(); j++)
		{
			//if(arBm[j].type() == _kSFTopPlate)			dGenSpacing  = dSpacingTop;
			//if(arBm[j].type() == _kSFBottomPlate)			dGenSpacing  = dSpacingBottom;
			//if(arBm[j].type() == _kSFTransom)			dGenSpacing  = dSpacingTransom;
			//if(arBm[j].type() == _kHeader)					dGenSpacing  = dSpacingHeader;
			//if(arBm[j].type() == _kSill)						dGenSpacing  = dSpacingSill;
			
			if(arBmVer[j].type() == _kStud)					dGenSpacing  = dSpacingStud;
			else
			continue;
			//if(arBm[j].type() == _kKingStud)				dGenSpacing  = dSpacingKingStud;
			//if(arBm[j].type() == _kSFSupportingBeam)	dGenSpacing  = dSpacingSuporrting;
			//if(arBm[j].type() == _kSFStudLeft)				dGenSpacing  = dSpacingStudLeft;
			//if(arBm[j].type() == _kSFStudRight)			dGenSpacing  = dSpacingStudRight;
			//if(arBm[j].type() == _kSFJackUnderOpening)	dGenSpacing  = dSpacingJacksU;
			//if(arBm[j].type() == _kSFJackOverOpening)	dGenSpacing  = dSpacingJacksO;
			
			//if(arBm[j].type() == _kSFAngledTPRight || arBm[j].type() == _kSFAngledTPLeft )	dGenSpacing  = dSpacingAngl;
			
						
			Body bdBm = arBmVer[j].envelopeBody();
			//bdBm.vis(j);
			PlaneProfile ppBm = bdBm.extractContactFaceInPlane(plOrg, el.zone(nZoneIndex).dH());
			
			PlaneProfile ppAux = ppSh;
			ppAux.intersectWith(ppBm);
			PLine plBm [] = ppAux.allRings();
			
			if(plBm.length() > 0)
			{	
				PLine plAux = plBm[0];
				plAux.vis(j);
				Point3d ptVert [] = plAux.vertexPoints(1);
				
				LineSeg lnseg (plAux.ptStart(), plAux.ptMid() );
				Point3d ptCent = lnseg.ptMid();
				//ptCent.vis(j);
				
				Vector3d vecxBm = arBmVer[j].vecX();

				double dbWidth = abs(vecxBm.dotProduct(plAux.ptStart()- plAux.ptMid()));
				
				if(dDistEdge < dbWidth*.5 )
				{
					lstPropDouble.setLength(0);
					lstPropDouble.append (dGenSpacing );
	
					lstPoints.setLength (0);
					lstPoints.append (el.ptOrg());
					lstPoints.append (ptCent- vecxBm*((dbWidth *.5) - dDistEdge));
					lstPoints.append (ptCent + vecxBm*((dbWidth *.5) - dDistEdge));						
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
					
					//ElemNail enBm (nZoneIndex, ptCent- vecxBm*((dbWidth *.5) - dDistEdge) , ptCent + vecxBm*((dbWidth *.5) - dDistEdge), dGenSpacing , nToolingIndex);
					//el.addTool(enBm);
				}
				else
				{
					lstPropDouble.setLength(0);
					lstPropDouble.append (dGenSpacing);
	
					lstPoints.setLength (0);
					lstPoints.append (el.ptOrg());
					lstPoints.append (ptCent- vecxBm*((dbWidth *.5)));
					lstPoints.append (ptCent + vecxBm*((dbWidth *.5)));						
					tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,lstPropInt, lstPropDouble,lstPropString );
					
					//ElemNail enBm (nZoneIndex, ptCent- vecxBm*((dbWidth *.5)), ptCent + vecxBm*((dbWidth *.5)), dGenSpacing , nToolingIndex);
					//el.addTool(enBm);
					reportNotice("\n"+ T("Please enter a little distance form edge for nail lines"));
					
				}
						
			
			}
			
		}
			
	}
		

Point3d ptDraw = _Pt0;
Display dspl (nToolingIndex);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
pl1.addVertex(ptDraw+vy*U(15));
pl1.addVertex(ptDraw-vy*U(15));
pl2.addVertex(ptDraw-vz*U(15));
pl2.addVertex(ptDraw+vz*U(15));
pl3.addVertex(ptDraw-vz*U(15));
pl3.addVertex(ptDraw+vz*U(15));

dspl.draw(pl1);
dspl.draw(pl2);
dspl.draw(pl3);


#End
#BeginThumbnail


#End
