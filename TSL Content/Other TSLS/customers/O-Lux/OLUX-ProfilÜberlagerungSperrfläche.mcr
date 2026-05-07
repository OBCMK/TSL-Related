#Version 8
#BeginDescription
Version 1.0   th@hsbCAD.de   26.04.2010
Diese TSL erzeugt eine Sperrflächen an den Profilüberlagerungen eines Elementes
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Diese TSL erzeugt eine Sperrflächen an den Profilüberlagerungen eines Elementes
/// </summary>

// basics and props
	U(1,"mm");
	double dEps = U(.1);
	PropDouble dEdgeOffset(0, 0, T("|Edge Offset|"));

// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }



	// collect the entities			
		PrEntity ssE(T("|Select element(s)|"), ElementWallSF());
		if (ssE.go())
			_Element= ssE.elementSet();

		/*Beam bm[0];
		if (_Element.length()<1)
		{
			PrEntity ssBm(T("|Select beam(s) to connect|"), Beam());
			if (ssBm.go())
				bm= ssBm.beamSet();
		}
		*/

	// declare the tsl props
		TslInst tslNew;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam bmAr[2];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[1];
		double dArProps[0];
		String sArProps[0];
		dArProps.append(dEdgeOffset);
		Map mapTsl;
		String sScriptname = scriptName();

		for (int i=0;i<_Element.length();i++)
		{
			Element el;
			el = _Element[i];
			Vector3d vz = el.vecZ();
			Beam bm[0];
			bm = el.beam();
			
			
			for (int b=0;b<bm.length();b++)
			{
				for (int c=0;c<bm.length()-1;c++)
				{
					if (b==c || bm[b].vecX().isParallelTo(bm[c].vecX()))continue;
					Body bdB = bm[b].envelopeBody();
					Body bdC = bm[c].envelopeBody();
					if(bdB.hasIntersection(bdC))
					{	
						bdB.intersectWith(bdC);
						
						// get the extremes in z of this body to identify the contactfcae					
						Point3d ptExtr[0];
						ptExtr = bdB.extremeVertices(-vz);
						if (ptExtr.length()<2) continue;
						
						int nDir=1;
						for (int f=0;f<ptExtr.length();f++)
						{
							Plane pn(ptExtr[f], vz*nDir);
							double d = (vz).dotProduct(el.ptOrg()-ptExtr[f]);
							
							// exclude contact inside of the frame zone
							if (d>.25*el.dBeamWidth()&& d<.5*el.dBeamWidth()) continue;
							
							PlaneProfile pp = bdB.extractContactFaceInPlane(pn,U(1));
							
							nArProps[0] = nDir;
							ptAr[0] = bdB.ptCen();
							bmAr[0]=bm[b];	
							bmAr[1]=bm[c];	
							tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
				

							nDir*=-1;
						}// next face
	
						
					}
				}	
				
			}
			
		}
		
		eraseInstance();
		return;	
	}
// end on insert

	
	PropInt nZone(0,1,T("|Zone|"));
	

// validate
	if (_Beam.length()<2 || !_Beam[0].element().bIsValid())	
	{
		eraseInstance();
		return;	
	}
	
// element
	Element el =_Beam[0].element();

	Vector3d vy = el.vecY();
	Vector3d vz = el.zone(nZone).vecZ();
	Vector3d vx = vy.crossProduct(vz);	
	_Pt0 = _Pt0 - vz*vz.dotProduct(_Pt0-el.zone(nZone).ptOrg());
	
// assignment
	assignToElementGroup(el,true,nZone,'E');
		
	Body bdB = _Beam[0].envelopeBody();
	Body bdC = _Beam[1].envelopeBody();
	;
	if(bdB.hasIntersection(bdC))
	{	
		bdB.intersectWith(bdC);
		//bdB.vis(b);	
		
		// get the extremes in z of this body to identify the contactfcae					
		Point3d ptExtr[0];
		ptExtr = bdB.extremeVertices(-vz);
		if (ptExtr.length()>1)
		{
			Plane pn(ptExtr[0], vz);
			double d = abs(vz.dotProduct(_Pt0-ptExtr[0]));
				
			// exclude contact inside of the frame zone
			if (d<.25*el.dBeamWidth())
			{
				PlaneProfile pp = bdB.extractContactFaceInPlane(pn,U(1));
				Display dp(3);
				dp.draw(pp);
				
				
				pp.shrink(-dEdgeOffset);
				// make it rectangular
				LineSeg ls = pp.extentInDir(vx);
				PLine pl(vz);
				pl.createRectangle(ls,vx,vy);
				pl.vis(1);
				
				// no nail
				if (pp.area()>pow(dEps,2))
				{
					ElemNoNail elNN(nZone,pl);
					el.addTool(elNN);	
				}
				else
				{
					eraseInstance();
					return;	
				}
			}
			else
			{
				eraseInstance();
				return;	
			}		
		}
	}	
	

#End
#BeginThumbnail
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
$`'__V?KD
`

#End
