#Version 8
#BeginDescription
Displays grain direction and/or Surface Quality in standard views. only to be applied to shopdrawing block defnitions
#Versions
Version 2.1 28.03.2023 HSB-18267 refusing requests of hsbGrainDirection

version  value="2.0" date="20jul16" author="thorsten.huck@hsbcad.com"
type check added to allow generic block definition 

alternative insertion in a paperspace viewport of an element supported 





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL stellt die Oberflächenqualität und die Faserrichtung dar.
/// </summary>

/// <insert=de>
/// hsbCAD Ansichtsfenster im Blockeditor wählen
/// </insert>


/// History
// #Versions
// 2.1 28.03.2023 HSB-18267 refusing requests of hsbGrainDirection , Author Thorsten Huck
///<version  value="2.0" date="20jul16" author="thorsten.huck@hsbcad.com"> type check added to allow generic block definition </version>
///<version  value="1.9" date="26oct15" author="thorsten.huck@hsbcad.com"> alternative insertion in a paperspace viewport of an element supported </version>
///<version  value="1.8" date="10apr13" author="th@hsbCAD.de"> the grain direction and it's information is displayed by dimRequests unless no requests are defined</version>
///<version  value="1.7" date="20mar13" author="th@hsbCAD.de"> tsl based text and pline dimrequests support scaling, linetype and dimstyles</version>
///<version  value="1.6" date="13mar13" author="th@hsbCAD.de"> custom display in front view added, tsl based text dimrequests supported</version>
///<version  value="1.5" date="08feb13" author="th@hsbCAD.de"> custom display of arrow in dependency of highest surface quality added</version>
///<version  value="1.4" date="05feb13" author="th@hsbCAD.de"> tsl based pline dimrequests supported</version>
///<version  value="1.3" date="08jan13" author="th@hsbCAD.de"> bugfix when no grain direction is set</version>
///<version  value="1.1" date="07jan13" author="th@hsbCAD.de"> bugfixes </version>
///<version  value="1.0" date="11dec12" author="th@hsbCAD.de"> initial </version>




// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));	
	PropInt nColor(0, 3, T("|Color|"));	
	PropDouble dTxtH(0,U(20),T("|Text Height|"));
				
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
		showDialog();
		Entity ents[0];
		PrEntity ssE(T("|Select a Shopdraw View|") + " " + T("|<Enter> to select a viewport in paperspace|"), ShopDrawView());
		if (ssE.go())
			ents = ssE.set();	
			
	
		if (ents.length()<1)
		{	
			Viewport vp = getViewport(T("|Select a viewport in paperspace|"));	
			_Viewport.append(vp);				
		}	
		else
			_Entity.append(ents[0]);
			
		_Pt0 = getPoint();
		//mg.dbErase();
		return;	
	}


// validate
	if (_Entity.length()<1 && _Viewport.length()<1)
	{
		reportMessage("\n" + scriptName() + " " + T("|invalid dependency.|"));
		eraseInstance();
		return;			
	}	


// get viewport if selected
	Viewport vp;
	if (_Viewport.length()>0) vp = _Viewport[0];
	
// the view		
	ShopDrawView sdv;
	for (int i=0; i<_Entity.length(); i++)
	{
		if (_Entity[i].bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)_Entity[i];
			break;	
		}
	}
	
	// get view data		
	int bError = 0; // 0 means FALSE = no error
	CoordSys ms2ps, ps2ms;
	
	   
	// interprete the list of ViewData in my _Map
	ViewData arViewData[0];
	int nIndFound=-1;
	if (sdv.bIsValid())
	{
		if (!bError && !sdv.bIsValid()) bError = 1;
		arViewData = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
		nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
	}
	else
	{
		arViewData.append(vp.viewData());
		nIndFound = ViewData().findDataForViewport(arViewData, vp);// find the viewData for my view		
	}
	if (!bError && nIndFound<0) bError = 2; // no viewData found
	
	double dViewScale=1;
	Entity ents[0];
	if (!bError)
	{
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view
		dViewScale=vwData.dScale();
		// collect the entities of the view
			ents = vwData.showSetDefineEntities();
	}	

// the inverse transformation
	ps2ms = ms2ps;
	ps2ms.invert();	

	
// the display	
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	double dSize = dTxtH;	

// declare cache of childs
	ChildPanel childs[0]; 
		
// get at least one panel as reference
	Sip sip;
	
// in vieport mode is selected we expect an element with at least one panel
	if (ents.length()==1 && ents[0].bIsKindOf(Element()) && ((Element)ents[0]).sip().length()>0)
	{
		Element el = (Element)ents[0];
		Sip sips[] = el.sip();	
		sip = sips[0];
	}
// draw something in block definition mode of multipage
	else if (ents.length()<1 )//|| !ents[0].bIsKindOf(Sip()))	
	{
		if (arViewData.length()<1)dp.draw(scriptName() + " " + T("|Setup|"),_Pt0,_XW,_YW,0,1);
		return;
	}
// take first entity as defining entity
	else if (ents[0].bIsKindOf(Sip()))
	{
		sip = (Sip)ents[0];
	}
	else
		return;

// ref point
	Point3d ptRef = _Pt0;
	Vector3d vx = sip.vecX();
	Vector3d vy = sip.vecY();
	Vector3d vz = sip.vecZ();

// collect connected tsl's
	Entity entTool[] = sip.eToolsConnected();
	TslInst tsls[0];
	for (int i=0;i<entTool.length();i++)
	{
		TslInst tsl = (TslInst)entTool[i];
		if (!tsl.bIsValid())continue;
		tsls.append(tsl);
	}


// the SQ's
	SipStyle style(sip.style());

// collect quality and overrides
	String sQualities[0];
	sQualities.append(style.surfaceQualityTop());
	sQualities.append(style.surfaceQualityBottom());
	String sOverrides[0];
	sOverrides.append(sip.surfaceQualityOverrideTop());
	sOverrides.append(sip.surfaceQualityOverrideBottom());
	for (int i=0;i<sOverrides.length();i++)
		if (sOverrides[i]!="")sQualities[i] = sOverrides[i];

// sectional views
	if (ps2ms.vecZ().isPerpendicularTo(vz))
	{
		
		ptRef.transformBy(ps2ms);
		ptRef = ptRef.projectPoint(Plane(sip.ptCen(),vz),0);
	
	// point for text on opposite side
		Point3d ptRef2 =ptRef;		
		
	// locate ref points
		ptRef.transformBy(vz*sip.dH()*.5);
		ptRef2.transformBy(-vz*sip.dH()*.5);	
		
	// create the symbol in modelspace
		Vector3d vxS=ps2ms.vecX(), vyS=ps2ms.vecY();
		if (vxS.isParallelTo(vz))
		{
			if(vxS.isCodirectionalTo(vz))
			{
				vxS =ps2ms.vecY();
				vyS =ps2ms.vecX();
			}	
			else
			{
				vxS =ps2ms.vecY();
				vyS =-ps2ms.vecX();			
			}
		}
		else if (vyS.isParallelTo(vz) && !vyS.isCodirectionalTo(vz))
		{
			vyS *=-1;			
		}
		
	// create symbol
		Vector3d vxTriangle=vxS, vyTriangle=vyS;
		Point3d ptRefTriangle = ptRef;
		
	// in custom mode show the triangle on the highest surface quality side
		if (projectSpecial().find("KLH",0)>-1)
		{
			SurfaceQualityStyle sqTop=sip.surfaceQualityOverrideTop();
			SurfaceQualityStyle sqBottom=sip.surfaceQualityOverrideBottom();
			
			if (sqTop.quality()<sqBottom.quality())
			{
				reportMessage("\n"+sqTop.quality()+ " " + sqBottom.quality());
				ptRefTriangle = ptRef2;
				vxTriangle*=-1;
				vyTriangle*=-1;
				ptRef.transformBy(-vyTriangle*.6*dSize);
				ptRef2.transformBy(vyTriangle*1.6*dSize);
			}
			else
			{
				ptRef.transformBy(vyS*1.6*dSize);
				ptRef2.transformBy(-vyS*.6*dSize);
			}
		}
	// standard
		else
		{
			ptRef.transformBy(vyS*1.6*dSize);
			ptRef2.transformBy(-vyS*1.6*dSize);				
		}
		
		PLine plTriangle(vz);			
		plTriangle.addVertex(ptRefTriangle );
		plTriangle.addVertex(ptRefTriangle -(.5*vxTriangle-vyTriangle)*dSize);	
		plTriangle.addVertex(ptRefTriangle +(.5*vxTriangle+vyTriangle)*dSize);
		plTriangle.close();	
		plTriangle.transformBy(ms2ps);
	
	// transform vecs to PS
		ptRef.transformBy(ms2ps);
		ptRef2.transformBy(ms2ps);
	
		
		vxS.transformBy(ms2ps);
		vyS.transformBy(ms2ps);
		
	// draw
		dp.draw(PlaneProfile(plTriangle),_kDrawFilled);
		dp.draw(sQualities[0], ptRef, vxS, vyS,0,0, _kDevice);
		dp.draw(sQualities[1], ptRef2, vxS, vyS,0,0, _kDevice);
	
	}
	// end sectional views


// front and other views
	// depreciated 1.8, uses dimRequest instead
	/*else if (projectSpecial().find("KLH",0)<0)
	{

	// preset the location of the grain direction to center (in case no tsl can be found)
		ptRef = sip.ptCen();
		
	// grain direction 
		vz = sip.vecZ();
		Vector3d vxGrain = sip.woodGrainDirection();
		int bHasNoGrainDirection=vxGrain.bIsZeroLength();
		if (bHasNoGrainDirection)vxGrain = vx;
		
		Vector3d vyGrain = vxGrain.crossProduct(-vz);		
		vxGrain.transformBy(ms2ps);
		vyGrain.transformBy(ms2ps);			
		if (vxGrain.isCodirectionalTo(-ms2ps.vecX()))
		{
			vxGrain*=-1;
			vyGrain*=-1;				
		}
		else if (vxGrain.isCodirectionalTo(-ms2ps.vecY()))
		{
			vxGrain*=-1;
			vyGrain*=-1;				
		}			
		
	// retrieve any panelGrain tsl for the location
		Entity entTool[] = sip.eToolsConnected();
		int bOk;
		for (int i=0;i<tsls.length();i++)
		{
			TslInst tsl = tsls[i];
			String sName= tsl.scriptName().makeUpper();

			if (sName.find("GRAINDIRECTION",0)>-1 && !vxGrain.bIsZeroLength())
			{
				bOk=true;
				ptRef = tsl.ptOrg();
				if (childs.length()<1)
					ptRef.transformBy(ms2ps);
				break;
			}
		}
		if (!bOk)
		{
			ptRef = sip.ptCen();	
			ptRef.transformBy(ms2ps);
		}		

	// draw grain direction symbol	
		PLine pl(vz);
		double dLL = 3*dTxtH;
		pl.addVertex(ptRef +  (vxGrain*.5*dLL - vyGrain*dLL/5));
		pl.addVertex(ptRef +  (vxGrain*dLL));	
		pl.addVertex(ptRef + (-vxGrain*dLL));	
		pl.addVertex(ptRef + (-vxGrain*.5*dLL + vyGrain*dLL/5));	
		if (bHasNoGrainDirection)	dp.draw(pl);

	// swap quality if seen from other side
		if(ps2ms.vecZ().isParallelTo(vz) && !ps2ms.vecZ().isCodirectionalTo(vz))	
			sQualities.swap(0,1);		
	// draw quality		
		dp.draw(sip.name(),ptRef ,vxGrain,vyGrain,0,3,_kDevice);
		dp.draw(sQualities[0]+" ("+sQualities[1]+")",ptRef ,vxGrain,vyGrain,0,-3,_kDevice);
	}
	*/

// collect dimrequests from attached tsl's and draw if view direction matches
	Map  mapRequest, mapRequests;
	String sParentKey=scriptName();
	for (int t=0;t<tsls.length();t++)
	{
	// do not perform dimRequest of graindirection for KLH
		String sName= tsls[t].scriptName().makeUpper();
		if(sName.find("GRAINDIRECTION",0)>-1) continue; //projectSpecial().find("KLH",0)>-1 && 
		
	// get all dim Requests	
		mapRequests= tsls[t].map().getMap("DimRequest[]");
		if (mapRequests.length()<1)continue;
		for (int i=0;i<mapRequests.length();i++)
		{
			mapRequest=mapRequests.getMap(i);
			Vector3d vzView = mapRequest.getVector3d("AllowedView");
			if (!vzView.isParallelTo(ps2ms.vecZ())) continue;
		
		// PLine Request
			if (mapRequest.hasPLine("pline"))
			{
				int nDrawFilled = mapRequest.getInt("DrawFilled");
				Display dp(mapRequest.getInt("color"));
				if (mapRequest.hasString("lineType"))dp.lineType(mapRequest.getString("lineType"));
				PLine pl = mapRequest.getPLine("pline");
				PlaneProfile pp(pl);
				
			// scale if this is required
				if (mapRequest.hasPoint3d("ptScale"))
				{
					Point3d ptScale= mapRequest.getPoint3d("ptScale");
					double dScale =1/dViewScale;
					CoordSys csScale;
					CoordSys cs = pp.coordSys();
					csScale.setToAlignCoordSys(ptScale,cs.vecX() ,cs.vecY(),cs.vecZ(),ptScale,cs.vecX() *dScale ,cs.vecY()*dScale ,cs.vecZ()*dScale );
					pp.transformBy(csScale);	
					pp.transformBy(ms2ps);
					if (nDrawFilled!=0)
						dp.draw(pp,nDrawFilled);
					else
						dp.draw(pp);							
				}		
				else
				{
					pl.transformBy(ms2ps);
					if (nDrawFilled!=0)
						dp.draw(PlaneProfile(pl),nDrawFilled);
					else
						dp.draw(pl);					
				}

			}	
		// Text Request
			else if (mapRequest.hasString("text"))
			{
				Display dp(mapRequest.getInt("color"));
				String sDimStyle= mapRequest.getString("dimStyle");
				if (sDimStyle!="")dp.dimStyle(sDimStyle);							
				double dTxtHReq = mapRequest.getDouble("textHeight");
				if (dTxtHReq<=0)
					dp.textHeight(dTxtH*dViewScale);
				else
					dp.textHeight(dTxtHReq*dViewScale);				
				String sLineType= mapRequest.getString("lineType");
				if (sLineType!="")
				{
					//reportMessage("\nlinetype = " + sLineType);
					dp.lineType(sLineType);	
				}		
				int nDeviceMode = mapRequest.getInt("deviceMode");
				
				Vector3d vecX = mapRequest.getVector3d("vecX");
				Vector3d vecY = mapRequest.getVector3d("vecY");
				double dXFlag = mapRequest.getDouble("dXFlag");
				double dYFlag = mapRequest.getDouble("dYFlag");
				Point3d ptLoc = mapRequest.getPoint3d("ptLocation");
				String sTxt= mapRequest.getString("text");
								
				// scale if this is required
				if (mapRequest.hasPoint3d("ptScale"))
				{
					Point3d ptScale= mapRequest.getPoint3d("ptScale");
					double dScale =1/dViewScale;
					CoordSys cs(ptLoc, vecX,vecY, vecX.crossProduct(vecY));
					CoordSys csScale;
					csScale.setToAlignCoordSys(ptScale,cs.vecX() ,cs.vecY(),cs.vecZ(),ptScale,cs.vecX() *dScale ,cs.vecY()*dScale ,cs.vecZ()*dScale );
					ptLoc.transformBy(csScale);	
				}

				ptLoc.transformBy(ms2ps);
				vecX.transformBy(ms2ps);vecX.normalize();
				vecY.transformBy(ms2ps);vecY.normalize();
								
				if (nDeviceMode == _kDevice)
					dp.draw(sTxt,ptLoc,_XW, _YW, dXFlag, dYFlag);//,_kDeviceX);
				else
					dp.draw(sTxt,ptLoc,vecX, vecY, dXFlag, dYFlag);//,_kDeviceX);
				
			}
			
		}
	}
			
	








#End
#BeginThumbnail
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
M=@NQ#C)[<G\Z5.C3C.+2:>OX"I8>E"<&HM-WZ]CNZ***[ST@HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Y+XF_\`)/-4_P"V
M7_HU*P-5\'77B+P=X;U#2YT@U*QTZ(QX7:TIV(5`DR-I&&([9;MR:W_B;_R3
MS5/^V7_HU*R$\=V_A32/#UI?Z==/:S:3!(ES#@Y?:`4P<#@8).>XXYS7'6Y'
M4:J;67YG!7]FZK53:R_-EGP%XXNM?N9=&U2S>+4K2$M)+C:'*L%;<N!L;E>.
MF<].!5;X-?\`(H7?_7^__HN.JG@V.X\2_$'4?%R0W5GIYC"0AB5\_@(,\88#
M820#PVWKBK?P:_Y%"[_Z_P!__1<=32E*4H7UW^:T(H2E*<')W^*S[K0]$HHH
MKN/2"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@"&YM;>]MVM[NWBG@?&Z.5`RM@Y&0>.H%,DL+*:Q%C+:6[V855%NT8,>%Q@;
M>F!@8^E6:*5D*R"JUGI]EIT)AL;2"UB+;BD$012>!G`'7@?E5FBG8++<****
M!A1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!152;4K*WO[6PFN8TN[K=Y,);YGV@DD#T`'
M6K=`!1110`4444`%%%5+'4K+4TF>QN8[A(93#(T9R`X`)&?;(H`MT444`%%%
M%`!1110`4444`%%%%`!136940L[!5`R23@"DCD26-9(SN1AE3ZB@!]%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M<9XX\5?V5;'3[.3_`$V5?G8'_5*?ZGM^?I65:M&C!SD;X?#SQ%14X;LAU[XA
M1Z9J,EG8VR7/E</(7PN[N!ZXKGKWXIZI#"SBVLXU'3Y6)_G7*VEK/>W4=M;1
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
;@%E`'Y<UTEE"UM8P0,06CC"DCIP*L44`?__9
`



#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="Version">
      <str nm="Comment" vl="HSB-18267 refusing requests of hsbGrainDirection" />
      <int nm="MajorVersion" vl="2" />
      <int nm="MinorVersion" vl="1" />
      <str nm="Date" vl="3/28/2023 1:53:09 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End