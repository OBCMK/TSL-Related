#Version 8
#BeginDescription
#Versions:
1.1 19/06/2024 HSB-22250: Initial: Add block display of the connectors Marsel Nakuci
1.0 18/06/2024 HSB-22250: Initial Marsel Nakuci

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
//region <History>
// #Versions
// 1.1 19/06/2024 HSB-22250: Initial: Add block display of the connectors Marsel Nakuci
// 1.0 18/06/2024 HSB-22250: Initial Marsel Nakuci

/// <insert Lang=en>
/// Select entities
/// </insert>

// <summary Lang=en>
// This tsl connects panels with Hilti HCWL connector
// Connectors are used to connect 2 perpendicular panels
// The 2 panels can be both vertical or one horizontal and the other vertical
// </summary>

// commands
// command to insert the tool
// ^C^C(defun c:TSLCONTENT() (hsb_ScriptInsert "hsbCLT-Hilti")) TSLCONTENT
// optional commands of this tool
// ^C^C(defun c:TSLCONTENT() (hsb_RecalcTslWithKey (_TM "|RecalcKey|") (_TM "|UserPrompt|"))) TSLCONTENT
//endregion

//region Constants 
	U(1,"mm");	
	double dEps=U(.1);
	int nDoubleIndex,nStringIndex,nIntIndex;
	String sDoubleClick="TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev","hsbTSLDebugController");
		if (mo.bIsValid()){Map m=mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug=true;break;}}
		if(bDebug)reportMessage("\n"+scriptName()+" starting "+_ThisInst.handle());
	}
	String sDefault=T("|_Default|");
	String sLastInserted=T("|_LastInserted|");
	String category=T("|General|");
	String sNoYes[]={ T("|No|"),T("|Yes|")};
	String sBlockName="HCWL";
	String sBlockPath = _kPathHsbCompany + "\\Block";
	int bBlockFound=true;
	if (_BlockNames.findNoCase(sBlockName ,- 1) < 0)
	{
		bBlockFound=false;
		String files[]=getFilesInFolder(sBlockPath);
		String fileName=sBlockName;
		if (files.findNoCase(fileName+".dwg",-1)>-1)
		{
			sBlockName=sBlockPath+"\\" + fileName + ".dwg";
			bBlockFound=true;
		}
	}
	
//end Constants//endregion

//region Functions
	
//region cleanUpPline
	// this function will clean plines
	// it will remove points inside a line
	// it will leave only the corner points of a pline
	Map cleanUpPline(PLine plIn)
	{ 
		Map _m;
		Point3d pts[]=plIn.vertexPoints(false);
		CoordSys csPl=plIn.coordSys();
		PLine plOut;
		
		if(pts.length()<3)
		{ 
			_m.setPLine("pl",plIn);
			return _m;
		}
		
		Point3d ptsAddition[0];  
		Point3d ptsFinal[0];  
		int nIndicesAdd[0];
		for (int p=0;p<pts.length()-2;p++) 
		{ 
			Point3d ptP=pts[p];
			ptP.vis(1);
			Vector3d vecDirP;
			Line lnp;
			for (int j=p+1;j<pts.length()-1;j++) 
			{ 
				Point3d ptJ=pts[j];
				if(j==p+1)
				{ 
					// first point
					vecDirP=ptJ-ptP;
					vecDirP.normalize();
					lnp=Line(ptP,vecDirP);
				}
				else
				{ 
					Vector3d vecDirJ=ptJ-ptP;
					vecDirJ.normalize();
					Vector3d vecDirJ1=ptJ-pts[j-1];
					vecDirJ1.normalize();
					if(abs(abs(vecDirP.dotProduct(vecDirJ))-1.0)<.1*dEps
					&& abs(abs(vecDirP.dotProduct(vecDirJ1))-1.0)<.1*dEps)
					{
						// parallel
						ptsAddition.append(pts[j-1]);
						nIndicesAdd.append(j);
					}
					else
					{ 
						// new direction
						break;
					}
				}
			}//next j
		}//next p
		
		for (int p=0;p<pts.length();p++) 
		{ 
			if(nIndicesAdd.find(p)<0)
			{
				ptsFinal.append(pts[p]); 
			}
		}//next p
		
		for (int p=0;p<ptsFinal.length();p++) 
		{ 
			ptsFinal[p].vis(6); 
		}//next p
		
		if(ptsAddition.length()>0)
		{ 
			// addition points found
			plOut=PLine(csPl.vecZ());
			for (int p=0;p<ptsFinal.length();p++) 
			{ 
				plOut.addVertex(ptsFinal[p]);
			}//next p
			_m.setPoint3dArray("ptsAddition",ptsAddition);
		}
		else
		{ 
			plOut=plIn;
		}
		
		_m.setPLine("pl",plOut);
		return _m;
//		return plOut;
	}
//End cleanUpPline//endregion
	
//region distinguishMaleFemaleFrom2Sips
// this routine will find which panel is the male and
// which one is the female
	Map distinguishMaleFemaleFrom2Sips(Sip _sips[])
	{ 
		// this will return which is the male and which is the female
		// between 2 panels
		Map _m;
		
		if(_sips.length()!=2)
		{ 
			return _m;
		}
		
		Sip _sipMale=_sips[0];
		Sip _sipFemale=_sips[1];
		
		Vector3d vecZmale=_sipMale.vecZ();
		Vector3d vecZfemale=_sipFemale.vecZ();
		
		if(!vecZmale.isPerpendicularTo(vecZfemale))
		{ 
			// not parallel
			_m.setInt("Error",true);
			return _m;
		}
		double dAllowedGap=U(50);
		// projected in vecZmale they must have a gap
		Plane pn(_sipMale.ptCen(), vecZmale);
		PlaneProfile ppMale=_sipMale.envelopeBody().shadowProfile(pn);
		PlaneProfile ppFemale=_sipFemale.envelopeBody().shadowProfile(pn);
		//
		PlaneProfile ppMaleShrink=ppMale;
		PlaneProfile ppFemaleShrink=ppFemale;
		ppMaleShrink.shrink(U(1));
		ppFemaleShrink.shrink(U(1));
		
		PlaneProfile ppMaleExtend=ppMale;
		PlaneProfile ppFemaleExtend=ppFemale;
		ppMaleExtend.shrink(-.5*dAllowedGap);
		ppFemaleExtend.shrink(-.5*dAllowedGap);
//		ppMaleShrink.vis(1);
//		ppFemaleShrink.vis(1);
		
		if(!ppMaleShrink.intersectWith(ppFemaleShrink) && ppMaleExtend.intersectWith(ppFemaleExtend))
		{ 
			// no intersection the shrinked profiles and close enough
			_m.setEntity("male", _sipMale);
			_m.setEntity("female", _sipFemale);
			return _m;
		}
		else
		{ 
			// check the other way
			_sipMale=_sips[1];
			_sipFemale=_sips[0];
			pn=Plane (_sipMale.ptCen(), vecZmale);
			ppMale=_sipMale.envelopeBody().shadowProfile(pn);
			ppFemale=_sipFemale.envelopeBody().shadowProfile(pn);
			//
			ppMaleShrink=ppMale;
			ppFemaleShrink=ppFemale;
			ppMaleShrink.shrink(U(1));
			ppFemaleShrink.shrink(U(1));
			
			ppMaleExtend=ppMale;
			ppFemaleExtend=ppFemale;
			ppMaleExtend.shrink(-.5*dAllowedGap);
			ppFemaleExtend.shrink(-.5*dAllowedGap);
			if(!ppMaleShrink.intersectWith(ppFemaleShrink) && ppMaleExtend.intersectWith(ppFemaleExtend))
			{ 
				// no intersection the shrinked profiles and close enough
				_m.setEntity("male", _sipMale);
				_m.setEntity("female", _sipFemale);
				return _m;
			}
		}
		
		_m.setInt("Error",true);
		return _m;
	}
//End distinguishMaleFemaleFrom2Sips//endregion


//region getSipConnections
// based on the 	_nConnectionType, this function will
// return all connections male-female
	Map getSipConnections(Sip _sips[],int _nConnectionType)
	{ 
		Map _m;
		if(_sips.length()<2)
		{ 
			// needed at least 2 panels
			String sError=T("|At least 2 panels needed|");
			_m.setString("sError",sError);
			_m.setInt("Error",true);
			return _m;
		}
		if(_nConnectionType==1)
		{ 
			// all male-female couples
			for (int s=0;s<_sips.length();s++) 
			{ 
				Sip sipS=_sips[s];
				
				Vector3d vecZs=sipS.vecZ();
				for (int sj=s+1;sj<_sips.length();sj++) 
				{ 
					Map mMales;
					Map mFemales;
					Sip sipSj=_sips[sj];
					Vector3d vecZsj=sipSj.vecZ();
					
					// check that are normal
					if(!vecZs.isPerpendicularTo(vecZsj))
					{ 
						// not parallel
						continue;
					}
					// get the male and the female
					Sip _sipMale=sipS;
					Sip _sipFemale=sipSj;
					
					// projected in vecZmale they must have a gap
					Sip _sipsIn[0];
					_sipsIn.append(sipS);
					_sipsIn.append(sipSj);
					Map _mOut=distinguishMaleFemaleFrom2Sips(_sipsIn);
					if(_mOut.getInt("Error"))
					{ 
						continue;
					}
					mMales.appendEntity("sip",_mOut.getEntity("male"));
					mFemales.appendEntity("sip",_mOut.getEntity("female"));
					Map mMaleFemales;
					mMaleFemales.appendMap("males", mMales);
					mMaleFemales.appendMap("females", mFemales);
					_m.appendMap("malefemales", mMaleFemales);
				}//next sj
			}//next s
		}
		return _m;
	}
//End getSipConnections//endregion 

//region getConnectionSideOf2Panels
// this will return the connection side
// for L/corner connections
// it will return the inner side of the connection
	Map getConnectionSideOf2Panels(Sip _sips[])
	{ 
		Map _m;
		if(_sips.length()!=2)
		{ 
			return _m;
		}
		
		Sip _sipMale=_sips[0];
		Sip _sipFemale=_sips[1];
		
		Vector3d vecZmale=_sipMale.vecZ();
		Vector3d vecZfemale=_sipFemale.vecZ();
		
		if(!vecZmale.isPerpendicularTo(vecZfemale))
		{ 
			_m.setString("sError","mConnectionSide2Panels: "+T("|Panels not parallel|"));
			return _m;
		}
	//
		Plane pn(_sipFemale.ptCen(),vecZfemale);
		PlaneProfile ppFemale=_sipFemale.envelopeBody().shadowProfile(pn);
		PlaneProfile ppMale=_sipMale.envelopeBody().shadowProfile(pn);
		
		Vector3d _vecDir=vecZmale.crossProduct(vecZfemale);
		_vecDir.normalize();
		
		Point3d ptL=_sipMale.ptCen()-.5*_sipMale.dH()*_sipMale.vecZ();
		Point3d ptR=_sipMale.ptCen()+.5*_sipMale.dH()*_sipMale.vecZ();
		
		PlaneProfile ppStripL(pn),ppStripR(pn);
		ppStripL.createRectangle(LineSeg(ptL-_vecDir*U(10e4),
			ptL+_vecDir*U(10e4)-_sipMale.vecZ()*U(10e4)),_sipMale.vecZ(),_vecDir);
		ppStripR.createRectangle(LineSeg(ptR-_vecDir*U(10e4),
			ptR+_vecDir*U(10e4)+_sipMale.vecZ()*U(10e4)),_sipMale.vecZ(),_vecDir);
		
		// default side is on the left
		Vector3d _vecSide=-_sipMale.vecZ();
		int nSide=1;//left
		ppStripL.intersectWith(ppFemale);
		ppStripR.intersectWith(ppFemale);
		if(ppStripR.area()>ppStripL.area())
		{ 
			_vecSide*=-1;
			nSide=-1;
		}
//		_vecSide.vis(_sipMale.ptCen());
		_m.setVector3d("vecSide", _vecSide);
		_m.setInt("Side",nSide);
		
		
	// calculate the distribution line	
		PlaneProfile _ppCommon=ppMale;
		_ppCommon.intersectWith(ppFemale);
		
	// get extents of profile
		LineSeg _segCommon=_ppCommon.extentInDir(_vecDir);
		Point3d _ptStart=_segCommon.ptStart();
		Point3d _ptEnd=_segCommon.ptEnd();
		
		
		Plane pnMale(_sips[0].ptCen()+.5*_sips[0].dH()*_vecSide, _vecSide);
		Vector3d _vecFemale=_sips[1].vecZ();
		if(_vecFemale.dotProduct(_sips[0].ptCen()-_sips[1].ptCen())<0)
		{ 
			_vecFemale=-_sips[1].vecZ();
		}
		Plane pnFemale(_sips[1].ptCen()+.5*_sips[1].dH()*_vecFemale,_vecFemale);
		Line ln=pnMale.intersect(pnFemale);
		
		_ptStart=ln.closestPointTo(_ptStart);
		_ptEnd=ln.closestPointTo(_ptEnd);
		
		Point3d _ptMid=.5*(_ptStart+_ptEnd);
		
		_m.setPoint3d("ptStart",_ptStart);
		_m.setPoint3d("ptEnd",_ptEnd);
		_m.setPoint3d("ptMid",_ptMid);
		_m.setVector3d("vecDir",_vecDir);
		return _m;
		
	}
//End getConnectionSideOf2Panels//endregion

//region getDistributionLineOf2Panels
// Dependent on the side provided as argument
// this routine will return the distribution line of 2 perpendicular panels
Map getDistributionLineOf2Panels(Sip _sips[],int _nSide)
{ 
	Map _m;
	if(_sips.length()!=2)
	{ 
		return _m;
	}
	
	Sip _sipMale=_sips[0];
	Sip _sipFemale=_sips[1];
	Vector3d vecZmale=_sipMale.vecZ();
	Vector3d vecZfemale=_sipFemale.vecZ();
	Vector3d _vecSide=-_sipMale.vecZ();
	if(_nSide==-1)_vecSide=_sipMale.vecZ();
	Plane pnMale(_sips[0].ptCen()+.5*_sips[0].dH()*_vecSide, _vecSide);
	Vector3d _vecFemale=_sips[1].vecZ();
	if(_vecFemale.dotProduct(_sips[0].ptCen()-_sips[1].ptCen())<0)
	{ 
		_vecFemale=-_sips[1].vecZ();
	}
	Plane pnFemale(_sips[1].ptCen()+.5*_sips[1].dH()*_vecFemale,_vecFemale);
	
	Line ln=pnMale.intersect(pnFemale);
	
	Plane pn(_sipFemale.ptCen(),vecZfemale);
	PlaneProfile ppFemale=_sipFemale.envelopeBody().shadowProfile(pn);
	PlaneProfile ppMale=_sipMale.envelopeBody().shadowProfile(pn);
	
// calculate the distribution line	
	PlaneProfile _ppCommon=ppMale;
	_ppCommon.intersectWith(ppFemale);
	
	Vector3d _vecDir=vecZmale.crossProduct(vecZfemale);
	_vecDir.normalize();
// get extents of profile
	LineSeg _segCommon=_ppCommon.extentInDir(_vecDir);
	Point3d _ptStart=_segCommon.ptStart();
	Point3d _ptEnd=_segCommon.ptEnd();
	
	
	_ptStart=ln.closestPointTo(_ptStart);
	_ptEnd=ln.closestPointTo(_ptEnd);
	Point3d _ptMid=.5*(_ptStart+_ptEnd);
		
	_m.setPoint3d("ptStart",_ptStart);
	_m.setPoint3d("ptEnd",_ptEnd);
	_m.setPoint3d("ptMid",_ptMid);
	_m.setVector3d("vecDir",_vecDir);
	
	return _m;
}
//End getDistributionLineOf2Panels//endregion


//region calcDistribution
// this routine calculates the distribution
// it requires a map that contain the information
// for the calculation of distribution
// it returns a map with the distributed points
	Map calcDistribution(Map _min)
	{ 
		Map _m;
		
		Point3d _ptsDis[0];
		// input data
		double _dPartLength=_min.getDouble("PartLength");
		Point3d _pt0Start=_min.getPoint3d("pt0Start");
		Point3d _pt0End=_min.getPoint3d("pt0End");
		double _dOffsetBottom=_min.getDouble("OffsetBottom");
		double _dOffsetTop=_min.getDouble("OffsetTop");
		double _dOffsetBetween=_min.getDouble("OffsetBetween");
		Vector3d _vecDistribution=_min.getVector3d("vecDistribution");
		int _nDistribution=_min.getInt("evenDistribution");
		
		int nDistributionType=_min.getInt("DistributionType");
		
		if(nDistributionType==0)
		{ 
			// type 0, in a single row, default type
			Vector3d _vecDir=_pt0End-_pt0Start;
			_vecDir.normalize();
			if(_min.hasVector3d("vecDistribution"))
			{
				_vecDir=_vecDistribution;
			}
			Point3d _pt1=_pt0Start+_vecDir*_dOffsetBottom;
			Point3d _pt2 =_pt0End-_vecDir*(_dOffsetTop+_dPartLength);
			
			double _dDistTot = (_pt2 - _pt1).dotProduct(_vecDir);
			if (_dDistTot < 0)
			{
				String sTxt=T("|no distribution possible|");
				_m.setString("sTxt",sTxt);
				_m.setInt("Error",true);
				return _m;
			}
			if(_dOffsetBetween>=0)
			{ 
				// distance is defined
				if(_nDistribution==1)
				{ 
					// even distribution
					double dDistMod=_dOffsetBetween+_dPartLength;
					int iNrParts=_dDistTot/dDistMod;
					double dNrParts=_dDistTot/dDistMod;
					if (dNrParts-iNrParts>0)iNrParts+=1;
					
					double dDistModCalc = 0;
					if (iNrParts != 0)
						dDistModCalc = _dDistTot / iNrParts;
						
					// first point
					Point3d pt;
					pt=_pt0Start+_vecDir*(_dOffsetBottom+_dPartLength/2);
					_ptsDis.append(pt);
					if (dDistModCalc>0)
					{
						for (int i=0;i<iNrParts;i++)
						{
							pt+=_vecDir*dDistModCalc;
							//					pt.vis(1);
							_ptsDis.append(pt);
						}
					}
				}
				else if(_nDistribution==0)
				{ 
					// fixed
					double dDistMod = _dOffsetBetween + _dPartLength;
					int iNrParts = _dDistTot / dDistMod;
		
					// calculated modular distance between subsequent parts
					double dDistModCalc = 0;
					dDistModCalc = dDistMod;
					// first point
					Point3d pt;
					pt=_pt0Start+_vecDir*(_dOffsetBottom+_dPartLength/2);
					_ptsDis.append(pt);
					if(dDistModCalc>0)
					{ 
						for (int i = 0; i < iNrParts; i++)
						{ 
							pt+=_vecDir*dDistModCalc;
				//					pt.vis(1);
							_ptsDis.append(pt);
						}
					}
					// last
					_ptsDis.append(_pt0End-_vecDir *(_dOffsetTop+_dPartLength/2));
				}
			}
			else
			{ 
				double dDistModCalc;
				//
				int nNrParts=-_dOffsetBetween/1;
				if (nNrParts==1)
				{
					dDistModCalc=_dOffsetBottom;
					_ptsDis.append(_pt0Start+_vecDir*_dOffsetBottom);
				}
				else
				{ 
					double dDistMod=_dDistTot/(nNrParts-1);
					dDistModCalc=dDistMod;
					int nNrPartsCalc=nNrParts;
					// clear distance between parts
					double dDistBet=dDistMod-_dPartLength;
					if (dDistBet<0)
					{
						// distance between 2 subsequent parts < 0
						dDistModCalc=_dPartLength;
						// nr of parts in between 
						nNrPartsCalc=_dDistTot/dDistModCalc;
						nNrPartsCalc+=1;
					}
					// first point
					Point3d pt;
					pt=_pt0Start+_vecDir*(_dOffsetBottom+_dPartLength/2);
					_ptsDis.append(pt);
		//			pt.vis(1);
					for (int i=0;i<(nNrPartsCalc-1);i++)
					{
						pt+=_vecDir*dDistModCalc;
						_ptsDis.append(pt);
					}//next i
				}
			}
	//
		}
		else if(nDistributionType==1)
		{ 
			// distribution in 2 directions, grid in x and y
			double _dDistanceX=_min.getDouble("DistanceX");
			double _dOffsetX=_min.getDouble("OffsetX");
			int _nNrX=_min.getInt("NrX");
			double _dDistanceY=_min.getDouble("DistanceY");
			double _dOffsetY=_min.getDouble("OffsetY");
			int _nNrY=_min.getInt("NrY");
			
			Point3d _pt=_min.getPoint3d("ptCen");
			Vector3d vx=_min.getVector3d("vx");
			Vector3d vn=_min.getVector3d("vn");
			Vector3d vy=vn.crossProduct(vx);
			vy.normalize();
			
			//
			Point3d _ptStart=_pt;
			_ptStart.vis(3);
			_ptStart+=vx*_dOffsetX+vy*_dOffsetY;
			int _nxSpace=_nNrX-1;
			if(_nNrX>1)
			{
				double _dxSpace=_nxSpace;
				_ptStart-=vx*.5*_dxSpace*_dDistanceX;
			}
			int _nySpace=_nNrY-1;
			if(_nNrY>1)
			{
				double _dySpace=_nySpace;
				_ptStart-=vy*.5*_dySpace*_dDistanceY;
			}
			Point3d pti=_ptStart;
			_ptStart.vis(6);
			for (int ix=0;ix<_nxSpace+1;ix++) 
			{ 
//				pti=_ptStart+ix*_dDistanceX*vx;
				for (int iy=0;iy<_nySpace+1;iy++) 
				{ 
					pti=_ptStart+ix*_dDistanceX*vx+iy*_dDistanceY*vy;
//					pti.vis(2);
					_ptsDis.append(pti);
				}//next iy
			}//next ix
			
			
			
		}
		_m.setPoint3dArray("ptsDis",_ptsDis);
		return _m;
	}
//End calcDistribution//endregion 

//region doToolingAtPanels
// It does the tooling at panels
Map doToolingAtPanels(Sip _sips[],Map _min)
{ 
	Map _m;
	if(_sips.length()<1)
	{ 
		// needed at least 2 panels
		String sError=T("|At least 1 panel needed|");
		_m.setString("sError",sError);
		_m.setInt("Error",true);
		return _m;
	}
	
	if(_sips.length()==2)
	{ 
		// tooling at 2 panels
		Sip _sipMale=_sips[0];
		Sip _sipFemale=_sips[1];
		
		Vector3d vecZmale=_sipMale.vecZ();
		Vector3d vecZfemale=_sipFemale.vecZ();
		
		if(!vecZmale.isPerpendicularTo(vecZfemale))
		{ 
			_m.setString("sError","mConnectionSide2Panels: "+T("|Panels not parallel|"));
			_m.setInt("Error",true);
			return _m;
		}
		
		//
		Vector3d _vecSide=-vecZmale;
		if(_min.hasInt("Side"))
		{ 
			if(_min.getInt("Side")==-1)
			{ 
				_vecSide=vecZmale;
			}
		}
		double _dOffsetZ=U(0);
		double _dOffsetY=U(0);
		if(_min.hasDouble("OffsetZ"))
		{ 
			_dOffsetZ=_min.getDouble("OffsetZ");
		}
		if(_min.hasDouble("OffsetY"))
		{ 
			_dOffsetY=_min.getDouble("OffsetY");
		}
		// depth at female panel
		double _dDepth=U(100);
		if(_min.hasDouble("Depth"))
		{ 
			_dDepth=_min.getDouble("Depth");
		}
		Point3d _ptsDis[]=_min.getPoint3dArray("pts");
		Vector3d _vecUp=vecZfemale;
		if(_vecUp.dotProduct((_sipMale.ptCen()-_sipFemale.ptCen()))<0)
		{ 
			_vecUp*=-1;
		}
		// do tooling at each point
		for (int p=0;p<_ptsDis.length();p++) 
		{ 
			_ptsDis[p].vis(3);
			
			// do the tooling at female
			if(_dDepth>0)
			{ 
				double _dLength = U(60);
				double _dDiameter=U(42);
				double _dWidth=_dDiameter;
				
				// 
	//			Point3d _ptHouse=_ptsDis[p]-_vecSide*_dOffsetZ+_vecUp*_dOffsetY;
				Point3d _ptHouse=_ptsDis[p]-_vecSide*_dOffsetZ;
				Vector3d _vecXT=_vecSide;
				Vector3d _vecZT=_vecUp;
				Vector3d _vecYT=_vecZT.crossProduct(_vecXT);
				_vecYT.normalize();
				
				
				_vecXT.vis(_ptHouse,1);
				_vecYT.vis(_ptHouse,3);
				_vecZT.vis(_ptHouse,5);
				
	//			Mortise ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,1,0,0);
	//			ms.setExplicitRadius(U(21));
	//			ms.setRoundType(_kExplicitRadius);
	
				House ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,1,0,0);
				ms.setEndType(_kFemaleSide);
				ms.setRoundType(_kRound);
				
	//			ms.cuttingBody().vis(2);
	//			ms.addMeToGenBeamsIntersect(_sips);
				_sips[1].addTool(ms);
			}
			// tooling at male
			if(_dOffsetZ>0)
			{ 
	//			Point3d _ptHouse=_ptsDis[p]+_dOffsetY*_vecUp;
				Point3d _ptHouse=_ptsDis[p];
				Vector3d _vecXT=_vecUp;
				Vector3d _vecZT=_vecSide;
				Vector3d _vecYT=_vecZT.crossProduct(_vecXT);
				_vecYT.normalize();
				
				
				_vecXT.vis(_ptHouse,1);
				_vecYT.vis(_ptHouse,3);
				_vecZT.vis(_ptHouse,5);
				
				// bottom part
				double _dLength = 2*U(61)+2*_dOffsetY;
				double _dDiameter=U(42);
				double _dWidth=_dDiameter;
				double _dDepth=_dOffsetZ;
				
	//			House ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
				Mortise ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
				ms.setEndType(_kFemaleSide);
				ms.setExplicitRadius(U(21));
				ms.setRoundType(_kExplicitRadius);
				
	//			ms.setRoundType(_kRound);
				ms.cuttingBody().vis(2);
	//			ms.addMeToGenBeamsIntersect(_sips);
				_sips[0].addTool(ms);
				
				if(_dOffsetZ>U(13))
				{ 
					// top part
					_ptHouse=_ptsDis[p]+_vecUp*U(174)+_dOffsetY*_vecUp;
					_dLength = U(268);
					_dWidth=U(68);
					_dDepth=_dOffsetZ-U(13);
					Mortise ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
					ms.setExplicitRadius(U(21));
					ms.setRoundType(_kExplicitRadius);
					ms.setEndType(_kFemaleSide);
	//				ms.setRoundType(_kRounded);
	//				ms.cuttingBody().vis(2);
		//			ms.addMeToGenBeamsIntersect(_sips);
					_sips[0].addTool(ms);
				}
			}
		}//next p
	}
	else if(_sips.length()==1)
	{ 
		// tool at one panels
		Sip _sipMale=_sips[0];
		Vector3d vecZmale=_sipMale.vecZ();
		Vector3d _vecSide=-vecZmale;
		if(_min.hasInt("Side"))
		{ 
			if(_min.getInt("Side")==-1)
			{ 
				_vecSide=vecZmale;
			}
		}
		double _dOffsetZ=U(0);
		double _dOffsetY=U(0);
		if(_min.hasDouble("OffsetZ"))
		{ 
			_dOffsetZ=_min.getDouble("OffsetZ");
		}
		if(_min.hasDouble("OffsetY"))
		{ 
			_dOffsetY=_min.getDouble("OffsetY");
		}
		// depth at female panel
		double _dDepth=U(100);
		if(_min.hasDouble("Depth"))
		{ 
			_dDepth=_min.getDouble("Depth");
		}
		
		Point3d _ptsDis[]=_min.getPoint3dArray("pts");
		Vector3d _vecUp=_min.getVector3d("vecUp");
		
		// do tooling at each point
		for (int p=0;p<_ptsDis.length();p++) 
		{ 
			_ptsDis[p].vis(3);
			// tooling at male
			if(_dOffsetZ>0)
			{ 
	//			Point3d _ptHouse=_ptsDis[p]+_dOffsetY*_vecUp;
				Point3d _ptHouse=_ptsDis[p];
				Vector3d _vecXT=_vecUp;
				Vector3d _vecZT=_vecSide;
				Vector3d _vecYT=_vecZT.crossProduct(_vecXT);
				_vecYT.normalize();
				
				
				_vecXT.vis(_ptHouse,1);
				_vecYT.vis(_ptHouse,3);
				_vecZT.vis(_ptHouse,5);
				
				// bottom part
				double _dLength = 2*U(61)+2*_dOffsetY;
				double _dDiameter=U(42);
				double _dWidth=_dDiameter;
				double _dDepth=_dOffsetZ;
				
	//			House ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
				Mortise ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
				ms.setEndType(_kFemaleSide);
				ms.setExplicitRadius(U(21));
				ms.setRoundType(_kExplicitRadius);
				
	//			ms.setRoundType(_kRound);
				ms.cuttingBody().vis(2);
	//			ms.addMeToGenBeamsIntersect(_sips);
				_sips[0].addTool(ms);
				
				if(_dOffsetZ>U(13))
				{ 
					// top part
					_ptHouse=_ptsDis[p]+_vecUp*U(174)+_dOffsetY*_vecUp;
					_dLength = U(268);
					_dWidth=U(68);
					_dDepth=_dOffsetZ-U(13);
					Mortise ms(_ptHouse,_vecXT,-_vecYT,-_vecZT,_dLength,_dWidth,_dDepth*2,0,0,0);
					ms.setExplicitRadius(U(21));
					ms.setRoundType(_kExplicitRadius);
					ms.setEndType(_kFemaleSide);
	//				ms.setRoundType(_kRounded);
	//				ms.cuttingBody().vis(2);
		//			ms.addMeToGenBeamsIntersect(_sips);
					_sips[0].addTool(ms);
				}
			}
		}//next p
		
	}
	return _m;
}
//End doToolingAtPanels//endregion

//region drawSymbol
// it draws the tsl symbol
Map drawSymbol(Sip _sips[], Map _min)
{ 
	Map _m;
	if(_sips.length()<1)
	{ 
		// needed at least 1 panels
		String sError=T("|At least 1 panels needed|");
		_m.setString("sError",sError);
		_m.setInt("Error",true);
		return _m;
	}
	if(_sips.length()==2)
	{ 
		// 2 panels
		Sip _sipMale=_sips[0];
		Sip _sipFemale=_sips[1];
		
		Vector3d vecZmale=_sipMale.vecZ();
		Vector3d vecZfemale=_sipFemale.vecZ();
		
		if(!vecZmale.isPerpendicularTo(vecZfemale))
		{ 
			_m.setString("sError","mConnectionSide2Panels: "+T("|Panels not parallel|"));
			_m.setInt("Error",true);
			return _m;
		}
		
		//
		Vector3d _vecSide=-vecZmale;
		if(_min.hasInt("Side"))
		{ 
			if(_min.getInt("Side")==-1)
			{ 
				_vecSide=vecZmale;
			}
		}
		Point3d _ptsDis[]=_min.getPoint3dArray("pts");
		Vector3d _vecUp=vecZfemale;
		if(_vecUp.dotProduct((_sipMale.ptCen()-_sipFemale.ptCen()))<0)
		{ 
			_vecUp*=-1;
		}
		
		Display dp(3);
		if(_min.hasInt("Color"))
		{ 
			dp.color(_min.getInt("Color"));
		}
		double _dDiameter=U(42);
		for (int p=0; p<_ptsDis.length(); p++)
		{
			_ptsDis[p].vis(1);
			
			PLine plCirc;
			plCirc.createCircle(_ptsDis[p], _vecUp, _dDiameter/2.0);
			dp.draw(plCirc);
		}
	}
	else if(_sips.length()==1)
	{ 
		// one panel
		Sip _sipMale=_sips[0];
		Vector3d vecZmale=_sipMale.vecZ();
		//
		Vector3d _vecSide=-vecZmale;
		if(_min.hasInt("Side"))
		{ 
			if(_min.getInt("Side")==-1)
			{ 
				_vecSide=vecZmale;
			}
		}
		Point3d _ptsDis[]=_min.getPoint3dArray("pts");
		Vector3d _vecUp=_min.getVector3d("vecUp");
		Display dp(3);
		if(_min.hasInt("Color"))
		{ 
			dp.color(_min.getInt("Color"));
		}
		double _dDiameter=U(42);
		for (int p=0; p<_ptsDis.length(); p++)
		{
			_ptsDis[p].vis(1);
			
			PLine plCirc;
			plCirc.createCircle(_ptsDis[p], _vecUp, _dDiameter/2.0);
			dp.draw(plCirc);
		}
	}
	return _m;
}
//End drawSymbol//endregion 

//region getPanelEdges
// this will return the start,end and mid point for every edge
Map getPanelEdges(Sip _sip,Map _min)
{ 
	Map _m;
	Plane _pn(_sip.ptCen(),_sip.vecZ());
	
	
	PlaneProfile _pp=_sip.envelopeBody().shadowProfile(_pn);
	PLine _plOutters[]=_pp.allRings(true,false);
	if(_plOutters.length()!=1)
	{ 
		_m.setString("sError",T("|Unexpected, more then one panel contour found|"));
		_m.setInt("Error", true);
		return _m;
	}
	PLine _plOutter=_plOutters[0];
	Map mCleanUp=cleanUpPline(_plOutter);
	Point3d ptsAddition[]=mCleanUp.getPoint3dArray("ptsAddition");
	if(ptsAddition.length()>0)
	{ 
		_plOutter=mCleanUp.getPLine("pl");
	}
	Point3d _pts[]=_plOutter.vertexPoints(false);
	// edge points
	Point3d _ptStarts[0],_ptEnds[0],_ptMids[0];
	
	for (int p=0;p<_pts.length()-1;p++)
	{ 
		Point3d ptS=_pts[p];
		Point3d ptE=_pts[p+1];
		Point3d ptM=.5*(ptS+ptE);
		
		_ptStarts.append(ptS);
		_ptEnds.append(ptE);
		_ptMids.append(ptM);
	}//next p
	
	_m.setPoint3dArray("Starts",_ptStarts);
	_m.setPoint3dArray("Ends",_ptEnds);
	_m.setPoint3dArray("Mids",_ptMids);
	
	_m.setVector3d("vecPlane",_sip.vecZ());
	
	
	if(_min.length()>0)
	{ 
		Point3d _pt;
		if(_min.hasPoint3d("pt"))
		{ 
			// point is provided as argument, find the selected edge
			_pt=_min.getPoint3d("pt");
			
			int _nEdgeSelected=-1;
			double dDist=U(10e9);
			for (int p=0;p<_ptMids.length();p++) 
			{ 
				double dDistI=(_ptMids[p]-_pt).length();
				if(dDistI<dDist)
				{ 
					dDist=dDistI;
					_nEdgeSelected=p;
				}
			}//next p
			if(_nEdgeSelected>-1)
			{ 
				_m.setInt("IndexEdgeSelected", _nEdgeSelected);
			}
		}
	}
	
	return _m;
}
//End getPanelEdges//endregion

//region getMainHardwareDefinition
// Writes the hardware for the hcwl	
HardWrComp getMainHardwareDefinition(int _nQty)
{ 
	String _sHWArticleNumber="2316495";
	HardWrComp _hwc(_sHWArticleNumber, _nQty);
	String _sHWManufacturer = "Hilti";
	_hwc.setManufacturer(_sHWManufacturer);
	String _sHWModel ="Wood coupler HCWL 40x295 M12";
	_hwc.setModel(_sHWModel);
	String sHWDescription = "Faster and more efficient wood connector system for assembling prefabricated timber structures";
	_hwc.setDescription(sHWDescription);
	_hwc.setCategory(T("|Connector|"));
	_hwc.setRepType(_kRTTsl); // the repType is used to distinguish between predefined and custom components
	return _hwc;
}
//End getMainHardwareDefinitionl//endregion

//region drawBlock
// this will draw the block representation of the hcwl	
Map drawBlock(Map _min)
{ 
	Display dp(7);
	if(_min.hasInt("Color"))
	{ 
		dp.color(_min.getInt("Color"));
	}
	
	String sBlock=sBlockName;
	if(_min.hasString("BlockName"))
	{ 
		sBlock=_min.getString("BlockName");
	}
	Vector3d _vx=_XW;
	Vector3d _vy=_YW;
	Vector3d _vz=_ZW;
	if(_min.hasVector3d("vx"))
	{ 
		_vx=_min.getVector3d("vx");
	}
	if(_min.hasVector3d("vy"))
	{ 
		_vy=_min.getVector3d("vy");
	}
	if(_min.hasVector3d("vz"))
	{ 
		_vz=_min.getVector3d("vz");
	}
	double _dOffsetY=U(0);
	double _dOffsetZ=U(0);
	if(_min.hasDouble("OffsetY"))
	{
		_dOffsetY=_min.getDouble("OffsetY");
	}
	if(_min.hasDouble("OffsetZ"))
	{
		_dOffsetZ=_min.getDouble("OffsetZ");
	}
	
	Point3d _pts[]=_min.getPoint3dArray("pts");
	Block block(sBlock);
	for (int p=0;p<_pts.length();p++) 
	{ 
		Point3d _ptBlock=_pts[p]-U(22)*_vy+_vz*_dOffsetY+_dOffsetZ*_vy;
		dp.draw(block,_ptBlock,_vx,_vy,_vz);
	}//next p
	
	
}
//End drawBlock//endregion 
//End Functions//endregion 


//region Properties
	String sConnectionTypeName=T("|Connection Type|");
	// male-female means for each male one female
	// male-females means one male to multiple connected females
	// males-females means multiple colinear males to multile colinear females
//	String sConnectionTypes[]={T("|single panel|"),T("|male-female|"), T("|male-females|"),T("|males-females|")};
	String sConnectionTypes[]={T("|single panel|"),T("|male-female|")};
	PropString sConnectionType(nStringIndex++, sConnectionTypes, sConnectionTypeName);	
	sConnectionType.setDescription(T("|Defines the Connection Type|"));
	sConnectionType.setCategory(category);
	
// distribution properties
	category = T("|Distribution|");
	String sDistributionName=T("|Rule|");
	String sDistributions[]={ T("|Fixed Distribution|"),T("|Even Distribution|")};
	PropString sDistribution(nStringIndex++,sDistributions,sDistributionName);	
	sDistribution.setDescription(T("|Defines the distribution type|"));
	sDistribution.setCategory(category);	
	
	String sOffsetBottomName=T("|Start Offset|");
	PropDouble dOffsetBottom(nDoubleIndex++,U(350),sOffsetBottomName);
	dOffsetBottom.setDescription(T("|Defines the start offset|"));
	dOffsetBottom.setCategory(category);
	
	String sOffsetTopName=T("|End Offset|");
	PropDouble dOffsetTop(nDoubleIndex++,U(350),sOffsetTopName);
	dOffsetTop.setDescription(T("|Defines the end offset|"));
	dOffsetTop.setCategory(category);
	
	String sOffsetBetweenName=T("|Interdistance|");
	PropDouble dOffsetBetween(nDoubleIndex++,U(1000),sOffsetBetweenName);
	dOffsetBetween.setDescription(T("|Defines the interdistance|"));
	dOffsetBetween.setCategory(category);
	// tooling
	category=T("|Tooling|");
	String sOffsetZName=T("|Offset|")+" Z";
	PropDouble dOffsetZ(nDoubleIndex++, U(16), sOffsetZName);
	dOffsetZ.setDescription(T("|Defines the Offset of the tooling from the panel side|"));
	dOffsetZ.setCategory(category);
	
	String sOffsetYName=T("|Offset|")+" Y";
	PropDouble dOffsetY(nDoubleIndex++, U(0), sOffsetYName);
	dOffsetY.setDescription(T("|Defines the OffsetY in height.|"));
	dOffsetY.setCategory(category);
	
	String sDepthName=T("|Depth|");
	PropDouble dDepth(nDoubleIndex++, U(100), sDepthName);
	dDepth.setDescription(T("|Defines the milling depth at the female panel.|"));
	dDepth.setCategory(category);	
	
//End Properties//endregion 

//region jig
	String strJigAction1 = "strJigAction1";
	if (_bOnJig && _kExecuteKey == strJigAction1)
	{
		Vector3d vecView = getViewDirection();
		
		Display dpjig(3);
		Point3d ptJig = _Map.getPoint3d("_PtJig");
		Map mEdges=_Map.getMap("Edges");
		Point3d ptStarts[]=mEdges.getPoint3dArray("Starts");
		Point3d ptEnds[]=mEdges.getPoint3dArray("Ends");
		Point3d ptMids[]=mEdges.getPoint3dArray("Mids");
		// normal plane vector
		Vector3d _vn=mEdges.getVector3d("vecPlane");
		
		
		Plane pnCen(ptMids[0],_vn);
		ptJig=Line(ptJig,vecView).intersect(pnCen,U(0));
		// view plane
		Plane pnView(ptJig,vecView);
		// get the closest edge, and highlight
		
		int nEdgeSelected=-1;
		double dDist=U(10e9);
		for (int p=0;p<ptMids.length();p++) 
		{ 
			double dDistI=(ptMids[p]-ptJig).length();
			if(dDistI<dDist)
			{ 
				dDist=dDistI;
				nEdgeSelected=p;
			}
		}//next p
		
		if(nEdgeSelected>-1)
		{ 
			Vector3d vDir=ptStarts[nEdgeSelected]-ptEnds[nEdgeSelected];
			vDir.normalize();
			
			// project in the vecview plane
			vDir=vecView.crossProduct(vecView.crossProduct(vDir));
			vDir.normalize();
			
			
			Vector3d vNormal=vDir.crossProduct(vecView);
			
			PlaneProfile ppEdge(Plane(ptJig,_vn));
			
			// draw text
			Display dp(1);
			
			Point3d ptStartView=ptStarts[nEdgeSelected];
			Point3d ptEndView=ptEnds[nEdgeSelected];
			
			ptStartView=Line(ptStartView,vecView).intersect(pnView,U(0));
			ptEndView=Line(ptEndView,vecView).intersect(pnView,U(0));
			
			ppEdge.createRectangle(LineSeg(ptStartView-vNormal*U(5),
				ptEndView+vNormal*U(5)),vDir,vNormal);
			
			dpjig.draw(ppEdge);
			dpjig.draw(ppEdge,_kDrawFilled);
		}
		
		
		return;
	}
//End jig//endregion 

//region bOnInsert
	if(_bOnInsert)
	{
		if (insertCycleCount()>1) {eraseInstance();return;}
					
	// silent/dialog
		if (_kExecuteKey.length()>0)
		{
			String sEntries[]= TslInst().getListOfCatalogNames(scriptName());
			if (sEntries.findNoCase(_kExecuteKey,-1)>-1)
				setPropValuesFromCatalog(_kExecuteKey);
			else
				setPropValuesFromCatalog(sLastInserted);
		}
	// standard dialog
		else
			showDialog();
		
//	// prompt for male sips
//		Entity entsMale[0];
//		PrEntity ssE(T("|Select male panels|"), Sip());
//		if (ssE.go())
//			entsMale.append(ssE.set());
//		
//	// prompt for female sips
//		Entity entsFemale[0];
//		PrEntity ssE2(T("|Select female panels|"), Sip());
//		if (ssE2.go())
//			entsFemale.append(ssE2.set());
	
	
		int nConnectionType=sConnectionTypes.find(sConnectionType);
		if(nConnectionType==0)
		{ 
			// Distribution at single panel
			Sip sip=getSip(T("|Select the Panel|"));
			// prompt the edge selection
			
			String sStringStart = "|Select edge or|";
			String sStringPrompt = T(sStringStart)+" [Finish]";
			PrPoint ssP(sStringPrompt);
			
			Map mapArgs;
			int nGoJig=-1;
			
			// calculate all the panel edges
			Map mEdges=getPanelEdges(sip,Map());
			
			//
			mapArgs.setMap("Edges",mEdges);
			
			while (nGoJig != _kNone)
			{
				nGoJig=ssP.goJig(strJigAction1, mapArgs);
				
				if (nGoJig==_kOk)
				{ 
					// get the edge and create the tsl
					Vector3d vecView=getViewDirection();
					Point3d ptJig=ssP.value();
					Point3d ptMids[]=mEdges.getPoint3dArray("Mids");
					// normal plane vector
					Vector3d _vn=mEdges.getVector3d("vecPlane");
					Plane pnCen(ptMids[0],_vn);
					ptJig=Line(ptJig,vecView).intersect(pnCen,U(0));
					
				// create TSL
					TslInst tslNew; Vector3d vecXTsl=_XW; Vector3d vecYTsl=_YW;
					GenBeam gbsTsl[]={sip}; 
					Entity entsTsl[]={}; 
					Point3d ptsTsl[]={ptJig};
					int nProps[]={}; 
					double dProps[]={dOffsetBottom,dOffsetTop,dOffsetBetween,
						dOffsetZ,dOffsetY,dDepth};
					String sProps[]={sConnectionType,sDistribution};
					Map mapTsl;
					// distribution at single panel
					mapTsl.setInt("mode",2);
					
					tslNew.dbCreate(scriptName(),vecXTsl,vecYTsl,gbsTsl,entsTsl,
						ptsTsl,nProps,dProps,sProps,_kModelSpace,mapTsl);
					
				}
				else if(nGoJig==_kKeyWord)
				{ 
					if (ssP.keywordIndex()==0)
					{ 
						// finish was clicked
						nGoJig=_kNone;
					}
				}
				else if(nGoJig==_kCancel )
				{ 
				// cancel is clicked
					nGoJig=_kNone;
				}
				
			}
			eraseInstance();
			return;
		}
		
	// at first support one male with multiple females
	// prompt for sips
		Entity entsMale[0];
		PrEntity ssE(T("|Select male panels|"), Sip());
		if (ssE.go())
			entsMale.append(ssE.set());
		
		for (int e=entsMale.length()-1; e>=0 ; e--) 
		{ 
			Sip sip=(Sip)entsMale[e];
			if(!sip.bIsValid())
			{ 
				entsMale.removeAt(e);
			}
		}//next e
		for (int e=0;e<entsMale.length();e++) 
		{ 
			Sip sipE=(Sip)entsMale[e];
			if(sipE.bIsValid())
			{ 
				if(_Sip.find(sipE)<0)
				{ 
					_Sip.append(sipE);
				}
			}
		}//next e
		
		
		
	// prompt for sips
		Entity entsFemale[0];
		PrEntity ssE2(T("|Select female panels|"), Sip());
		if (ssE2.go())
			entsFemale.append(ssE2.set());
		
		for (int e=entsFemale.length()-1; e>=0 ; e--) 
		{ 
			Sip sip=(Sip)entsFemale[e];
			if(!sip.bIsValid())
			{ 
				entsFemale.removeAt(e);
			}
		}//next e
		
		for (int e=0;e<entsFemale.length();e++) 
		{ 
			Sip sipE=(Sip)entsFemale[e];
			if(sipE.bIsValid())
			{ 
				if(_Sip.find(sipE)<0)
				{ 
					_Sip.append(sipE);
				}
			}
		}//next e
		_Map.setInt("mode", 0);
		
		return;
	}
// end on insert	__________________//endregion
//return;
int nMode=_Map.getInt("mode");
int nConnectionType=sConnectionTypes.find(sConnectionType);
setKeepReferenceToGenBeamDuringCopy(_kAllBeams);
if(nMode==0)
{ 
	// distribution mode, after insert
	// male-female
	// every male with every female
//	return;
	// get all possible couples, and create tsls
	Map mOut=getSipConnections(_Sip,nConnectionType);
	
//	return;
// create TSL
	TslInst tslNew;	Vector3d vecXTsl=_XW; Vector3d vecYTsl=_YW;
	GenBeam gbsTsl[]={}; Entity entsTsl[]={}; Point3d ptsTsl[]={_Pt0};
	int nProps[]={};
	double dProps[]={dOffsetBottom,dOffsetTop,dOffsetBetween,
		dOffsetZ,dOffsetY,dDepth};
	String sProps[]={sConnectionType,sDistribution};
	Map mapTsl;
	
	for (int c=0;c<mOut.length();c++) 
	{ 
		Map mc=mOut.getMap(c);
		
		Map mMales=mc.getMap("males");
		Map mFemales=mc.getMap("females");
		
		if(nConnectionType==1)
		{ 
			// male-female
			mapTsl.setInt("mode",1);
			// one male one female
			Entity entMale=mMales.getEntity("sip");
			Entity entFemale=mFemales.getEntity("sip");
			Sip sipMale=(Sip)entMale;
			Sip sipFemale=(Sip)entFemale;
			
			gbsTsl.setLength(0);
			gbsTsl.append(sipMale);
			gbsTsl.append(sipFemale);
			//
			tslNew.dbCreate(scriptName(),vecXTsl,vecYTsl,gbsTsl,entsTsl,
				ptsTsl,nProps,dProps,sProps,_kModelSpace,mapTsl);
		}
	}//next c
	eraseInstance();
	return;
}
else if(nMode==1)
{ 
	
	// one male with one female
	sConnectionType.setReadOnly(_kHidden);
	Sip sipMale;
	Sip sipFemale;
	_ThisInst.setAllowGripAtPt0(false);
	if(_Sip.length()==2)
	{ 
		sipMale=_Sip[0];
		sipFemale=_Sip[1];
	}
	
	if(!sipMale.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|No male panel found|"));
		eraseInstance();
		return;
	}
	
	if(!sipFemale.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|No female panel found|"));
		eraseInstance();
		return;
	}
	
	// 
	// basic information
	Point3d ptCen=sipMale.ptCen();
	Vector3d vecX=sipMale.vecX();
	Vector3d vecY=sipMale.vecY();
	Vector3d vecZ=sipMale.vecZ();
	
	Point3d ptCen1=sipFemale.ptCen();
	Vector3d vecX1=sipFemale.vecX();
	Vector3d vecY1=sipFemale.vecY();
	Vector3d vecZ1=sipFemale.vecZ();
	
	assignToGroups(sipMale);
	assignToGroups(sipFemale);
	_Pt0=ptCen;
	
	
	sipMale.envelopeBody().vis(1);
	sipFemale.envelopeBody().vis(3);
	
	// on dbcreate  for corner connection, insert on the inner side
	if(_bOnDbCreated || bDebug)
	{
		Map mConnectionSide=getConnectionSideOf2Panels(_Sip);
		
		if(!mConnectionSide.hasInt("Side"))
		{ 
			String sError=mConnectionSide.getString("sError");
			reportMessage("\n"+scriptName()+" "+sError);
			eraseInstance();
			return;
		}
		_Map.setInt("Side",mConnectionSide.getInt("Side"));
	}
	
	if(!_Map.hasInt("Side"))
	{ 
		// initialize
		_Map.setInt("Side",1);
	}
	
	
//region Trigger FlipSide
	String sTriggerFlipSide = T("|Flip Side|");
	addRecalcTrigger(_kContextRoot, sTriggerFlipSide );
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipSide)
	{
		_Map.setInt("Side",-_Map.getInt("Side"));
		setExecutionLoops(2);
		return;
	}//endregion
	// side 1-> -vecZ
	// side -1->vecZ
	
	int nSide=_Map.getInt("Side");
	Vector3d vecSide=-vecZ;
	if(nSide==-1)vecSide=vecZ;
	vecSide.vis(ptCen);
	
	// get the common distribution zonebetween male and female
	Map mDistributionLine = getDistributionLineOf2Panels(_Sip, nSide);
	Point3d ptMidDistribution=mDistributionLine.getPoint3d("ptMid");
	Point3d ptStartDistribution=mDistributionLine.getPoint3d("ptStart");
	Point3d ptEndDistribution=mDistributionLine.getPoint3d("ptEnd");;
	Vector3d vecDirDistribution=mDistributionLine.getVector3d("vecDir");
	ptMidDistribution.vis(3);
	ptStartDistribution.vis(3);
	ptEndDistribution.vis(3);
	
	Line lnDistribution(ptMidDistribution, vecDirDistribution);
	
	
	// calculate the distribution points
	int nDistribution=sDistributions.find(sDistribution);
	Map minDistribution;
	{ 
		double dPartLength=0;
		minDistribution.setDouble("PartLength", dPartLength);
		minDistribution.setPoint3d("pt0Start",ptStartDistribution);
		minDistribution.setPoint3d("pt0End",ptEndDistribution);
		minDistribution.setDouble("OffsetBottom", dOffsetBottom);
		minDistribution.setDouble("OffsetTop", dOffsetTop);
		minDistribution.setDouble("OffsetBetween", dOffsetBetween);
		minDistribution.setVector3d("vecDistribution", vecDirDistribution);
		minDistribution.setInt("evenDistribution", nDistribution);
	}
	Map mDistribution=calcDistribution(minDistribution);
	Display dp(7);
	if (mDistribution.getInt("Error"))
	{
		dp.color(1);
		String sText=mDistribution.getString("sTxt");;
		dp.draw(sText,ptMidDistribution,_XW,_YW,0,0,_kDeviceX);
		return;
	}
	Point3d ptsDis[]=mDistribution.getPoint3dArray("ptsDis");
//	for (int p=0;p<ptsDis.length();p++) 
//	{ 
//		ptsDis[p].vis(1); 
//	}//next p
	
//region Trigger ReiheAufloesen
	String sTriggerReiheAufloesen = "Reihe auflösen";
	addRecalcTrigger(_kContextRoot, sTriggerReiheAufloesen );
	if (_bOnRecalc && _kExecuteKey==sTriggerReiheAufloesen)
	{
		
	// create TSL
		TslInst tslNew; Vector3d vecXTsl=_XW; Vector3d vecYTsl=_YW;
		GenBeam gbsTsl[2]; Entity entsTsl[]={}; Point3d ptsTsl[]={_Pt0};
		int nProps[]={};
		double dProps[]={dOffsetBottom,dOffsetTop,dOffsetBetween,
			dOffsetZ,dOffsetY,dDepth};
		String sProps[]={sConnectionType,sDistribution};
		Map mapTsl;
		
		// 2 beams
		gbsTsl[0]=sipMale;
		gbsTsl[1]=sipFemale;
		// mapTsl
		mapTsl.setInt("mode",101);
		mapTsl.setInt("Side",nSide);
		
		for (int p=0;p<ptsDis.length();p++) 
		{ 
			ptsTsl[0]=ptsDis[p]; 
			
			tslNew.dbCreate(scriptName(),vecXTsl,vecYTsl,gbsTsl,entsTsl,
				ptsTsl,nProps,dProps,sProps,_kModelSpace,mapTsl);
		}//next p
		
		eraseInstance();
		return;
	}//endregion
	
	Map mInTooling;
	{ 
		mInTooling.appendPoint3dArray("pts",ptsDis);
		mInTooling.setInt("Side",nSide);
		mInTooling.setDouble("OffsetZ",dOffsetZ);
		mInTooling.setDouble("OffsetY",dOffsetY);
		mInTooling.setDouble("Depth",dDepth);
		
	}
	Map mTooling=doToolingAtPanels(_Sip, mInTooling);
	Map mInSymbol;
	{ 
		mInSymbol.appendPoint3dArray("pts",ptsDis);
		mInSymbol.setInt("Color", 6);
	}
	Map mDrawSymbol=drawSymbol(_Sip,mInSymbol);
	
	// Hardware//region
	// collect existing hardware
		HardWrComp hwcs[] = _ThisInst.hardWrComps();
		
	// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
		for (int i=hwcs.length()-1; i>=0 ; i--) 
			if (hwcs[i].repType() == _kRTTsl)
				hwcs.removeAt(i); 
	
	// declare the groupname of the hardware components
		String sHWGroupName;
		// set group name
		{ 
		// element
			// try to catch the element from the parent entity
			Element elHW =sipMale.element(); 
			// check if the parent entity is an element
			if (!elHW.bIsValid())	elHW = (Element)sipMale;
			if (elHW.bIsValid()) 	sHWGroupName=elHW.elementGroup().name();
		// loose
			else
			{
				Group groups[] = _ThisInst.groups();
				if (groups.length()>0)	sHWGroupName=groups[0].name();
			}		
		}
	// add main componnent
		{ 
			HardWrComp hwc=getMainHardwareDefinition(ptsDis.length());
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(sipMale);	
		// apppend component to the list of components
			hwcs.append(hwc);
		}
	// make sure the hardware is updated
		if (_bOnDbCreated)	setExecutionLoops(2);				
		_ThisInst.setHardWrComps(hwcs);	
	//endregion
	
	// draw body via Blocks
	Vector3d vecUp=sipFemale.vecZ();
	if(vecUp.dotProduct((sipMale.ptCen()-sipFemale.ptCen()))<0)
	{ 
		vecUp*=-1;
	}
	Map minBlock;
	{ 
		minBlock.setPoint3dArray("pts",ptsDis);
		minBlock.setVector3d("vz",vecUp);
		minBlock.setVector3d("vy",-vecSide);
		Vector3d vxBlock=vecSide.crossProduct(vecUp);
		vxBlock.normalize();
		minBlock.setVector3d("vx",vxBlock);
		minBlock.setString("BlockName",sBlockName);
		minBlock.setDouble("OffsetZ",dOffsetZ);
		minBlock.setDouble("OffsetY",dOffsetY);
	}
	Map mDrawBlock=drawBlock(minBlock);
	
	return;
}
else if(nMode==2)
{ 
	// distribution at single panel
	// wall at concrete floor
	sConnectionType.setReadOnly(_kHidden);
	Sip sip;
	if(_Sip.length()==1)
	{ 
		sip=_Sip[0];
	}
	if(!sip.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|One panel needed|"));
		eraseInstance();
		return;
	}
	Sip sipMale=sip;
	// basic information
	Point3d ptCen=sip.ptCen();
	Vector3d vecX=sip.vecX();
	Vector3d vecY=sip.vecY();
	Vector3d vecZ=sip.vecZ();
	_ThisInst.setAllowGripAtPt0(false);
	if(!_Map.hasInt("Side"))
	{ 
		// initialize
		_Map.setInt("Side",1);
	}
	
	assignToGroups(sipMale);
	//region Trigger FlipSide
	String sTriggerFlipSide = T("|Flip Side|");
	addRecalcTrigger(_kContextRoot, sTriggerFlipSide );
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipSide)
	{
		_Map.setInt("Side",-_Map.getInt("Side"));
		setExecutionLoops(2);
		return;
	}//endregion
	// side 1-> -vecZ
	// side -1->vecZ
	int nSide=_Map.getInt("Side");
	Vector3d vecSide=-vecZ;
	if(nSide==-1)vecSide=vecZ;
	vecSide.vis(ptCen);
	
	Point3d ptSide=ptCen+.5*sip.dH()*vecSide;
	
	Map mInAddition;
	{ 
		mInAddition.setPoint3d("pt",_Pt0);
	}
	// get the panel edges 
	Map mEdges=getPanelEdges(sip,mInAddition);
	// start,end,mid point of each edge
	Point3d ptMids[]=mEdges.getPoint3dArray("Mids");
	Point3d ptStarts[]=mEdges.getPoint3dArray("Starts");
	Point3d ptEnds[]=mEdges.getPoint3dArray("Ends");
	// get the edge
	int nIndexEdge=mEdges.getInt("IndexEdgeSelected");
	Vector3d vecDirDistribution=ptEnds[nIndexEdge]-ptStarts[nIndexEdge];
	vecDirDistribution.normalize();
	
	Point3d ptStartDistribution=ptStarts[nIndexEdge];ptStartDistribution+=vecSide*vecSide.dotProduct(ptSide-ptStartDistribution);
	Point3d ptEndDistribution=ptEnds[nIndexEdge];ptEndDistribution+=vecSide*vecSide.dotProduct(ptSide-ptEndDistribution);
	
	// calculate the distribution
	int nDistribution=sDistributions.find(sDistribution);
	Map minDistribution;
	{ 
		double dPartLength=0;
		minDistribution.setDouble("PartLength", dPartLength);
		minDistribution.setPoint3d("pt0Start",ptStartDistribution);
		minDistribution.setPoint3d("pt0End",ptEndDistribution);
		minDistribution.setDouble("OffsetBottom", dOffsetBottom);
		minDistribution.setDouble("OffsetTop", dOffsetTop);
		minDistribution.setDouble("OffsetBetween", dOffsetBetween);
		minDistribution.setVector3d("vecDistribution", vecDirDistribution);
		minDistribution.setInt("evenDistribution", nDistribution);
	}
	Map mDistribution=calcDistribution(minDistribution);
	Point3d ptsDis[]=mDistribution.getPoint3dArray("ptsDis");
	for (int p=0;p<ptsDis.length();p++) 
	{ 
		ptsDis[p].vis(1); 
	}//next p
	
	//region Trigger ReiheAufloesen
	String sTriggerReiheAufloesen = "Reihe auflösen";
	addRecalcTrigger(_kContextRoot, sTriggerReiheAufloesen );
	if (_bOnRecalc && _kExecuteKey==sTriggerReiheAufloesen)
	{
		
	// create TSL
		TslInst tslNew; Vector3d vecXTsl=_XW; Vector3d vecYTsl=_YW;
		GenBeam gbsTsl[1]; Entity entsTsl[]={}; Point3d ptsTsl[]={_Pt0};
		int nProps[]={};
		double dProps[]={dOffsetBottom,dOffsetTop,dOffsetBetween,
			dOffsetZ,dOffsetY,dDepth};
		String sProps[]={sConnectionType,sDistribution};
		Map mapTsl;
		
		// 2 beams
		gbsTsl[0]=sip;
		
		// mapTsl
		mapTsl.setInt("mode",102);
		mapTsl.setInt("Side",nSide);
		
		for (int p=0;p<ptsDis.length();p++) 
		{ 
			ptsTsl[0]=ptsDis[p]; 
			
			tslNew.dbCreate(scriptName(),vecXTsl,vecYTsl,gbsTsl,entsTsl,
				ptsTsl,nProps,dProps,sProps,_kModelSpace,mapTsl);
		}//next p
		
		eraseInstance();
		return;
	}//endregion
	
	// upwar vector
	Vector3d vecUp=vecZ.crossProduct(vecDirDistribution);
	if(vecUp.dotProduct(ptCen-ptMids[nIndexEdge])<0)
	{ 
		vecUp*=-1;
	}
	Map mInTooling;
	{ 
		mInTooling.appendPoint3dArray("pts",ptsDis);
		mInTooling.setInt("Side",nSide);
		mInTooling.setDouble("OffsetZ",dOffsetZ);
		mInTooling.setDouble("OffsetY",dOffsetY);
		mInTooling.setDouble("Depth",dDepth);
		
		mInTooling.setVector3d("vecUp",vecUp);
	}
	Map mTooling=doToolingAtPanels(_Sip, mInTooling);
	
	Map mInSymbol;
	{ 
		mInSymbol.appendPoint3dArray("pts",ptsDis);
		mInSymbol.setInt("Color", 6);
		mInSymbol.setVector3d("vecUp",vecUp);
	}
	Map mDrawSymbol=drawSymbol(_Sip,mInSymbol);
	
// Hardware//region
// collect existing hardware
	HardWrComp hwcs[] = _ThisInst.hardWrComps();
	
// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
	for (int i=hwcs.length()-1; i>=0 ; i--) 
		if (hwcs[i].repType() == _kRTTsl)
			hwcs.removeAt(i); 

// declare the groupname of the hardware components
	String sHWGroupName;
	// set group name
	{ 
	// element
		// try to catch the element from the parent entity
		Element elHW =sipMale.element(); 
		// check if the parent entity is an element
		if (!elHW.bIsValid())	elHW = (Element)sipMale;
		if (elHW.bIsValid()) 	sHWGroupName=elHW.elementGroup().name();
	// loose
		else
		{
			Group groups[] = _ThisInst.groups();
			if (groups.length()>0)	sHWGroupName=groups[0].name();
		}		
	}
// add main componnent
	{ 
		HardWrComp hwc=getMainHardwareDefinition(ptsDis.length());
		
		hwc.setGroup(sHWGroupName);
		hwc.setLinkedEntity(sipMale);	
	// apppend component to the list of components
		hwcs.append(hwc);
	}


// make sure the hardware is updated
	if (_bOnDbCreated)	setExecutionLoops(2);				
	_ThisInst.setHardWrComps(hwcs);	
//endregion
	
	Map minBlock;
	{ 
		minBlock.setPoint3dArray("pts",ptsDis);
		minBlock.setVector3d("vz",vecUp);
		minBlock.setVector3d("vy",-vecSide);
		Vector3d vxBlock=vecSide.crossProduct(vecUp);
		vxBlock.normalize();
		minBlock.setVector3d("vx",vxBlock);
		minBlock.setString("BlockName",sBlockName);
		minBlock.setDouble("OffsetZ",dOffsetZ);
		minBlock.setDouble("OffsetY",dOffsetY);
	}
	Map mDrawBlock=drawBlock(minBlock);
	
	return;
}
else if(nMode==101)
{ 
	// single instance at male-female panel
	// set to hidden the properties not needed
	sConnectionType.setReadOnly(_kHidden);
	sDistribution.setReadOnly(_kHidden);
	dOffsetBottom.setReadOnly(_kHidden);
	dOffsetTop.setReadOnly(_kHidden);
	dOffsetBetween.setReadOnly(_kHidden);
	
	// single instance at 2 panels
	Sip sipMale;
	Sip sipFemale;
	
	if(_Sip.length()==2)
	{ 
		sipMale=_Sip[0];
		sipFemale=_Sip[1];
	}
	
	if(!sipMale.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|No male panel found|"));
		eraseInstance();
		return;
	}
	
	if(!sipFemale.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|No female panel found|"));
		eraseInstance();
		return;
	}
	
	// 
	assignToGroups(sipMale);
	assignToGroups(sipFemale);
	// basic information
	Point3d ptCen=sipMale.ptCen();
	Vector3d vecX=sipMale.vecX();
	Vector3d vecY=sipMale.vecY();
	Vector3d vecZ=sipMale.vecZ();
	
	Point3d ptCen1=sipFemale.ptCen();
	Vector3d vecX1=sipFemale.vecX();
	Vector3d vecY1=sipFemale.vecY();
	Vector3d vecZ1=sipFemale.vecZ();
	
	
//	_Pt0=ptCen;
	
	sipMale.envelopeBody().vis(1);
	sipFemale.envelopeBody().vis(3);
	
	
	if(!_Map.hasInt("Side"))
	{ 
		// initialize
		_Map.setInt("Side",1);
	}
	
	//region Trigger FlipSide
	String sTriggerFlipSide = T("|Flip Side|");
	addRecalcTrigger(_kContextRoot, sTriggerFlipSide );
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipSide)
	{
		_Map.setInt("Side",-_Map.getInt("Side"));
		setExecutionLoops(2);
		return;
	}//endregion
	// side 1-> -vecZ
	// side -1->vecZ
	
	int nSide=_Map.getInt("Side");
	Vector3d vecSide=-vecZ;
	if(nSide==-1)vecSide=vecZ;
	vecSide.vis(ptCen);
	
	
	Map mDistributionLine = getDistributionLineOf2Panels(_Sip, nSide);
	Point3d ptMidDistribution=mDistributionLine.getPoint3d("ptMid");
	Vector3d vecDirDistribution=mDistributionLine.getVector3d("vecDir");
	Line lnDistribution(ptMidDistribution, vecDirDistribution);
	_Pt0=lnDistribution.closestPointTo(_Pt0);
	
	Point3d pts[0];pts.append(_Pt0);
	Map mInTooling;
	{ 
		
		mInTooling.appendPoint3dArray("pts",pts);
		mInTooling.setDouble("OffsetZ",dOffsetZ);
		mInTooling.setDouble("OffsetY",dOffsetY);
		mInTooling.setInt("Side",nSide);
		mInTooling.setDouble("Depth",dDepth);
	}
	Map mTooling=doToolingAtPanels(_Sip, mInTooling);
	Map mInSymbol;
	{ 
		mInSymbol.appendPoint3dArray("pts",pts);
		mInSymbol.setInt("Color", 6);
	}
	Map mDrawSymbol=drawSymbol(_Sip,mInSymbol);
	
	// Hardware//region
	// collect existing hardware
		HardWrComp hwcs[] = _ThisInst.hardWrComps();
		
	// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
		for (int i=hwcs.length()-1; i>=0 ; i--) 
			if (hwcs[i].repType() == _kRTTsl)
				hwcs.removeAt(i); 
	
	// declare the groupname of the hardware components
		String sHWGroupName;
		// set group name
		{ 
		// element
			// try to catch the element from the parent entity
			Element elHW =sipMale.element(); 
			// check if the parent entity is an element
			if (!elHW.bIsValid())	elHW = (Element)sipMale;
			if (elHW.bIsValid()) 	sHWGroupName=elHW.elementGroup().name();
		// loose
			else
			{
				Group groups[] = _ThisInst.groups();
				if (groups.length()>0)	sHWGroupName=groups[0].name();
			}		
		}
	// add main componnent
		{ 
			HardWrComp hwc=getMainHardwareDefinition(1);
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(sipMale);	
		// apppend component to the list of components
			hwcs.append(hwc);
		}
	// make sure the hardware is updated
		if (_bOnDbCreated)	setExecutionLoops(2);				
		_ThisInst.setHardWrComps(hwcs);	
	//endregion
	// draw body via Blocks
	Vector3d vecUp=sipFemale.vecZ();
	if(vecUp.dotProduct((sipMale.ptCen()-sipFemale.ptCen()))<0)
	{ 
		vecUp*=-1;
	}
	Map minBlock;
	{ 
		minBlock.setPoint3dArray("pts",pts);
		minBlock.setVector3d("vz",vecUp);
		minBlock.setVector3d("vy",-vecSide);
		Vector3d vxBlock=vecSide.crossProduct(vecUp);
		vxBlock.normalize();
		minBlock.setVector3d("vx",vxBlock);
		minBlock.setString("BlockName",sBlockName);
		minBlock.setDouble("OffsetZ",dOffsetZ);
		minBlock.setDouble("OffsetY",dOffsetY);
	}
	Map mDrawBlock=drawBlock(minBlock);
	
}
else if(nMode==102)
{ 
	// single instance at one panel
	// set to hidden the properties not needed
	sConnectionType.setReadOnly(_kHidden);
	sDistribution.setReadOnly(_kHidden);
	dOffsetBottom.setReadOnly(_kHidden);
	dOffsetTop.setReadOnly(_kHidden);
	dOffsetBetween.setReadOnly(_kHidden);
	
	Sip sipMale;
	if(_Sip.length()==1)
	{ 
		sipMale=_Sip[0];
	}
	
	if(!sipMale.bIsValid())
	{ 
		reportMessage("\n"+scriptName()+" "+T("|No male panel found|"));
		eraseInstance();
		return;
	}
	// basic information
	Point3d ptCen=sipMale.ptCen();
	Vector3d vecX=sipMale.vecX();
	Vector3d vecY=sipMale.vecY();
	Vector3d vecZ=sipMale.vecZ();
	Sip sip=sipMale;
	
	if(!_Map.hasInt("Side"))
	{ 
		// initialize
		_Map.setInt("Side",1);
	}
	assignToGroups(sipMale);
	//region Trigger FlipSide
	String sTriggerFlipSide = T("|Flip Side|");
	addRecalcTrigger(_kContextRoot, sTriggerFlipSide );
	if (_bOnRecalc && _kExecuteKey==sTriggerFlipSide)
	{
		_Map.setInt("Side",-_Map.getInt("Side"));
		setExecutionLoops(2);
		return;
	}//endregion
	// side 1-> -vecZ
	// side -1->vecZ
	
	int nSide=_Map.getInt("Side");
	Vector3d vecSide=-vecZ;
	if(nSide==-1)vecSide=vecZ;
	vecSide.vis(ptCen);
	
	Point3d ptSide=ptCen+.5*sip.dH()*vecSide;
	
	Map mInAddition;
	{ 
		mInAddition.setPoint3d("pt",_Pt0);
	}
	// get the panel edges 
	Map mEdges=getPanelEdges(sip,mInAddition);
	// start,end,mid point of each edge
	Point3d ptMids[]=mEdges.getPoint3dArray("Mids");
	Point3d ptStarts[]=mEdges.getPoint3dArray("Starts");
	Point3d ptEnds[]=mEdges.getPoint3dArray("Ends");
	// get the edge
	int nIndexEdge=mEdges.getInt("IndexEdgeSelected");
	Vector3d vecDirEdge=ptEnds[nIndexEdge]-ptStarts[nIndexEdge];
	vecDirEdge.normalize();
	
	Point3d ptMidEdge=ptMids[nIndexEdge];
	ptMidEdge+=vecSide*vecSide.dotProduct(ptSide-ptMidEdge);
	Line lnDistribution(ptMidEdge, vecDirEdge);
	_Pt0=lnDistribution.closestPointTo(_Pt0);
	
	Vector3d vecUp=vecZ.crossProduct(vecDirEdge);
	if(vecUp.dotProduct(ptCen-ptMids[nIndexEdge])<0)
	{ 
		vecUp*=-1;
	}
	Point3d pts[0];pts.append(_Pt0);
	Map mInTooling;
	{ 
		mInTooling.appendPoint3dArray("pts",pts);
		mInTooling.setInt("Side",nSide);
		mInTooling.setDouble("OffsetZ",dOffsetZ);
		mInTooling.setDouble("OffsetY",dOffsetY);
		mInTooling.setDouble("Depth",dDepth);
		
		mInTooling.setVector3d("vecUp",vecUp);
	}
	Map mTooling=doToolingAtPanels(_Sip, mInTooling);
	Map mInSymbol;
	{ 
		mInSymbol.appendPoint3dArray("pts",pts);
		mInSymbol.setInt("Color", 6);
		mInSymbol.setVector3d("vecUp",vecUp);
	}
	Map mDrawSymbol=drawSymbol(_Sip,mInSymbol);
	
	// Hardware//region
	// collect existing hardware
		HardWrComp hwcs[] = _ThisInst.hardWrComps();
		
	// remove any tsl repType: the assumption is that any hardware component of type _kRTTsl has been attached by this instance
		for (int i=hwcs.length()-1; i>=0 ; i--) 
			if (hwcs[i].repType() == _kRTTsl)
				hwcs.removeAt(i); 
	
	// declare the groupname of the hardware components
		String sHWGroupName;
		// set group name
		{ 
		// element
			// try to catch the element from the parent entity
			Element elHW =sipMale.element(); 
			// check if the parent entity is an element
			if (!elHW.bIsValid())	elHW = (Element)sipMale;
			if (elHW.bIsValid()) 	sHWGroupName=elHW.elementGroup().name();
		// loose
			else
			{
				Group groups[] = _ThisInst.groups();
				if (groups.length()>0)	sHWGroupName=groups[0].name();
			}		
		}
	// add main componnent
		{ 
			HardWrComp hwc=getMainHardwareDefinition(1);
			
			hwc.setGroup(sHWGroupName);
			hwc.setLinkedEntity(sipMale);	
		// apppend component to the list of components
			hwcs.append(hwc);
		}
	// make sure the hardware is updated
		if (_bOnDbCreated)	setExecutionLoops(2);				
		_ThisInst.setHardWrComps(hwcs);	
	//endregion
	
	Map minBlock;
	{ 
		minBlock.setPoint3dArray("pts",pts);
		minBlock.setVector3d("vz",vecUp);
		minBlock.setVector3d("vy",-vecSide);
		Vector3d vxBlock=vecSide.crossProduct(vecUp);
		vxBlock.normalize();
		minBlock.setVector3d("vx",vxBlock);
		minBlock.setString("BlockName",sBlockName);
		minBlock.setDouble("OffsetZ",dOffsetZ);
		minBlock.setDouble("OffsetY",dOffsetY);
	}
	Map mDrawBlock=drawBlock(minBlock);
	
}


#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS">
        <int nm="BREAKPOINT" vl="921" />
        <int nm="BREAKPOINT" vl="1619" />
        <int nm="BREAKPOINT" vl="1406" />
        <int nm="BREAKPOINT" vl="276" />
        <int nm="BREAKPOINT" vl="189" />
        <int nm="BREAKPOINT" vl="1451" />
        <int nm="BREAKPOINT" vl="38" />
      </lst>
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-22250: Initial: Add block display of the connectors" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="6/19/2024 3:41:53 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="HSB-22250: Initial" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="6/18/2024 11:17:21 AM" />
    </lst>
  </lst>
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End