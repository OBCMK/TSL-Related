#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
25.06.2009  -  version 1.01




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Fixes the electricall cabinet after generation
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="25.06.2009"></version>

/// <history>
/// AJ - 1.00 - 18.01.2009 - Pilot version
/// AS - 1.01 - 25.06.2009 - Dont remove sheeting zone 2, eraseInstance when job's doen
/// </history>

//Script uses mm
double dEps = U(.001,"mm");


if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//Insert

if( _bOnInsert )
{
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	//if (_kExecuteKey=="")
	//showDialog();

	//Select element(s)
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go())
	{
		_Element = ssE.elementSet();
	}
	return;
}//End bOnInsert

String sOpDetail[]={"MH_EL", "ALL"};

Element arSelectedElements[0];
Opening opSelect;

arSelectedElements=_Element;

for( int i=0;i<arSelectedElements.length();i++ )
{
	Element el = arSelectedElements[i];
	if( !el.bIsValid() ){
		continue;
	}
	
	//CoordSys
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	Opening opAll[0];

	_Pt0=csEl.ptOrg();

	Plane plnZ (csEl.ptOrg(), vzEl);	
	opAll=el.opening();
	
	Beam bmAll[]=el.beam();
	Beam bmVer[]=vxEl.filterBeamsPerpendicularSort(bmAll);
	Beam bmHor[]=vyEl.filterBeamsPerpendicularSort(bmAll);
	
	Sheet shZ2[]=el.sheet(2);
	
	if (bmVer.length()<1)
		continue;
	
	OpeningSF opSF[0];
	for ( int j=0;j<opAll.length();j++ )
	{
		
		OpeningSF op = (OpeningSF) opAll[j];
		if (op.bIsValid())
		{
			opSF.append(op);
		}
	}
	
	for ( int j=0;j<opSF.length();j++ )
	{
		OpeningSF op=opSF[j];
		String sOpDet=op.constrDetail();
		//reportNotice("\n"+sOpDet);

		if (sOpDetail.find(sOpDet, -1)==-1)
			continue;
			
		PlaneProfile ppOp(csEl);
		ppOp.joinRing(op.plShape(), FALSE);
		ppOp.shrink(U(3));
		
		LineSeg lsOp=ppOp.extentInDir(vxEl);
		
		double dHeightOp=abs(vyEl.dotProduct(lsOp.ptStart()-lsOp.ptEnd()));

		
		PlaneProfile ppAux (csEl);
		PlaneProfile ppAux2 (csEl);
		ppAux=ppOp;
		ppAux.transformBy(-vyEl*dHeightOp*.5);
		ppAux.unionWith(ppOp);
		ppAux2=ppOp;
		ppAux2.transformBy(vyEl*dHeightOp*.5);
		ppAux.unionWith(ppAux2);
		ppAux.vis(2);
//		for ( int s=0;s<shZ2.length();s++ )
//		{
//			Sheet sh=shZ2[s];
//			PlaneProfile ppSh(csEl);
//			ppSh=sh.profShape();
//			ppSh.intersectWith(ppAux);
//			if (ppSh.area()>U(1)*U(1))
//				sh.dbErase();
//		}
		int nErase=TRUE;
		Point3d ptLocationSplit=el.ptOrg();
		double dWidthBm=0;
		for ( int b=0;b<bmVer.length();b++ )
		{
			Beam bm=bmVer[b];
			PlaneProfile ppBm(csEl);
			ppBm=bm.realBody().shadowProfile(plnZ);
			
			ppBm.intersectWith(ppAux);
			if (ppBm.area()>U(1)*U(1))
			{
				if ((bm.dD(vzEl)>U(94)&& bm.dD(vzEl)<U(100)) && nErase)
				{
					ptLocationSplit=bm.ptCen();
					dWidthBm=bm.dD(vxEl);
					bm.dbErase();
					nErase=FALSE;
				}
				if (bm.dD(vzEl)>U(235))
				{
					bm.dbErase();
				}
			}
		}
		for ( int b=0;b<bmHor.length();b++ )
		{
			Beam bm=bmHor[b];
			PlaneProfile ppBm(csEl);
			ppBm=bm.realBody().shadowProfile(plnZ);
			
			ppBm.intersectWith(ppAux);
			if (ppBm.area()>U(1)*U(1))
			{
				if (bm.dD(vzEl)>U(94) && bm.dD(vzEl)<U(98))
				{
					bm.realBody().vis();
					if ((ptLocationSplit-el.ptOrg()).length()>U(1))
					{
						bm.dbSplit(ptLocationSplit+bm.vecX()*dWidthBm*0.5, ptLocationSplit-bm.vecX()*dWidthBm*0.5);
					}
				}
			}
		}
	}
}

		

//Erase this tsl.
eraseInstance();
return;





#End
#BeginThumbnail





#End
