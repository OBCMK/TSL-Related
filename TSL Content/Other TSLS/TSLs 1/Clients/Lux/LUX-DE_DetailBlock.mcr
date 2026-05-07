#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   16.12.2009
/// Kommas im Detailnamen werden bei der Übertragung zum Blocknamen gelöscht. Demzufolge muß z.B. der korrespondierende Block
/// eines Details "Standard 32,2" nun "Standard 322" heißen
/// Dieses TSL fügt Detailzeichnungen in Abhängigkeit der verwendeten Randdetails in den Modellbereich ein.
/// Die Blöcke müssen in der Zeichnung oder in <hsbCompany>\Block vorhanden sein.
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL fügt Detailzeichnungen in Abhängigkeit der verwendeten Randdetails in den Modellbereich ein.
/// Die Blöcke müssen in der Zeichnung oder in <hsbCompany>\Block vorhanden sein.
/// </summary>

/// <insert Lang=de>
/// Dieses TSL wird im Papierbereich eingefügt. Wählen Sie das Hauptansichtsfenster eines Dach/Deckenelementes
/// und den rechten oberen Bezugspunkt aus. Diese Instanz des TSL's bleibt unsichtbar und fügt eine Detailzeichnung hinzu,
/// wenn folgende Bedingungen erfüllt werden:
///    - es wurde dem aktuellen Element noch keine Detailzeichnung hinzugefügt
///    - das aktuelle Element ist vom Typ ElementRoof (Dach/Deckenelement)
///    - es konnte mindestens ein Block gefunden werden, welcher den gleichen Namen eines Randdetails hat. Die Blöcke werden
///      in der Zeichnung oder im Verzeichnis <hsbCompany>\Block gesucht
/// </insert>

/// <remark Lang=de>
/// Die Darstellung eines Details wird als TSL ausgeführt. Dieses TSL kann aufgelöst werden, so dass der Benutzer die Möglichkeit
/// einer Veränderung hat. Wird eine Detaildarstellung aufgelöst, so wird keine neue Instanz automatisch hinzugefügt.
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>


/// History
/// Version 1.1   th@hsbCAD.de   16.12.2009
/// Kommas im Detailnamen werden bei der Übertragung zum Blocknamen gelöscht. Demzufolge muß z.B. der korrespondierende Block
/// eines Details "Standard 32,2" nun "Standard 322" heißen
/// Version 1.0   th@hsbCAD.de   11.12.2009
/// initial

//basics and props
	Unit(1,"mm"); // script uses mm
	double dEps=U(.1);

	if (_bOnInsert) {
		if (insertCycleCount()>1) { eraseInstance(); return; }
		Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  		_Viewport.append(vp);
		_Pt0 = getPoint(); // select point
		reportNotice("\n" + scriptName() + " " + T("|appended|"));
		return;
	}	
// end on insert

// this script has various modes
	// Mode = 0	viewport mode, the instance is set in paperspace and controls if the block mode tsl's need to be inserted
	// Mode = 1  block display mode, requires 1 element, displays the block in modelspace
	int nMode = _Map.getInt("Mode");

	Display dp(1);
	// mode 0 does not display anything, one has to use the quickSelection via OPM to select the PS instance
	
	
// mode 0
	if (nMode==0)
	{
	// set the diameter of the 3 circles, shown during dragging
		setMarbleDiameter(U(4));
			
	// do something for the last appended viewport only
		if (_Viewport.length()==0) return; // _Viewport array has some elements
		Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
		_Viewport[0] = vp; // make sure the connection to the first one is lost
	
	// check if the viewport has hsb data
		if (!vp.element().bIsValid()) return;
	
		CoordSys ms2ps = vp.coordSys();
		CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
		Element el = vp.element();	
		setDependencyOnEntity(el);
	
		CoordSys cs;
		Point3d ptOrg;
		Vector3d vx,vy,vz;
	
		cs = el.coordSys();
		ptOrg = cs.ptOrg();
		vx=cs.vecX();
		vy=cs.vecY();
		vz=cs.vecZ();
	
		vx.vis(_Pt0,1);	
		
		double dScale = vp.dScale();
		
	// modelspace vectors
		Vector3d vxModel=_XW, vyModel=_YW;
		vxModel.transformBy(ps2ms);
		vyModel.transformBy(ps2ms);
		
	// insert a clone of this tsl in modelspace if not mapped with the element
		Map mapDetailBlock = el.subMap("DetailBlock");
		
		// uncomment next line for debugging purposes (will keep on inserting block display mode tsl's
		//mapDetailBlock .setInt("isInserted",false);	
		
		if (!mapDetailBlock.getInt("isInserted") && el.bIsKindOf(ElementRoof()))
		{
			// declare the tsl props
			TslInst tslNew;
			String sScriptName = scriptName(); // name of the script
			Vector3d vUcsX = vx;
			Vector3d vUcsY = vy;
			Beam bmAr[0];
			Entity entAr[0];
			Point3d ptAr[0];
			int nArProps[0];
			double dArProps[0];
			String sArProps[0];
			
			Map mapTsl;
			mapTsl.setInt("Mode",1);
			entAr.append(el);
			
			Point3d ptIns = _Pt0;
			ptIns.transformBy(ps2ms);
			ptAr.append(ptIns);

			tslNew.dbCreate(sScriptName , vUcsX , vUcsY , bmAr, entAr, ptAr, nArProps, dArProps, sArProps,_kModelSpace,mapTsl); // create new instance
			
			mapDetailBlock .setInt("isInserted",true);	
			el.setSubMap("DetailBlock",mapDetailBlock);	
		}
	}
// end mode 0


// mode 1
	if (nMode==1)
	{
	 // standards
	 	if (_Element.length()<1)
	 		return;		
		Element el = _Element[0];
		assignToElementGroup(el,true,0,'I');
		
		double dYMove = U(4000);
		Point3d ptRef = _Pt0;
	// loop edges
		ElementRoof elRoof = (ElementRoof)el;
		if (elRoof.bIsValid())
		{
			ElemRoofEdge edges[] = elRoof.elemRoofEdges();
			String sArDetails[0];
			for (int i=0; i<edges.length(); i++)
			{
				Vector3d vx = edges[i].vecDir();	
				Vector3d vy = vx.crossProduct(-el.vecZ());
				vy.vis(edges[i].ptNode(),2);			

				String detail = edges[i].constrDetail();
				// delete ',' from detail name
				int nFind = detail.find(",",0);
				if(nFind>-1) detail = detail.delete(nFind,1);
				
				if (detail!="" && sArDetails.find(detail)<0)
				{			
				// assign block and/or load it into dwg
					Block bl;
					if (_BlockNames.find(detail)>-1)	
						bl = Block(detail);
					else
						bl = Block(_kPathHsbCompany + "\\block\\" + detail+ ".dwg");	
						
					// verify detail/block relation
					if (_BlockNames.find(detail)<0)
						continue;		

					// collect each detail to avoid multiple displays
					sArDetails.append(detail);
					dp.draw(bl,ptRef,el.vecY(),el.vecX(),el.vecZ());
					ptRef.transformBy(-el.vecY()*dYMove);

				}	
			}// next i
			// if no blocks were appended/ shown reset the submap of this element and erase this instance
			if (sArDetails.length()<1)
			{
				Map mapDetailBlock = el.subMap("DetailBlock");
				mapDetailBlock .setInt("isInserted",false);	
				el.setSubMap("DetailBlock",mapDetailBlock);						
				eraseInstance();
				return;
			}
		}			
	}
// end mode 1


	

		
		
// this code to be used, if the ViewPortLayer is fixed (bug in 15.1.15 and 13.7)
			
		
// //basics and props
// 	Unit(1,"mm"); // script uses mm
// 	double dEps=U(.1);
// 	PropString sBlockName(0,_BlockNames , T("|Block Name|"));//_BlockNames
// 	PropDouble dScale(0, .2, T("|Scale factor|") );	
// 	if (_bOnInsert) {
// 		_Pt0 = getPoint(); // select point
// 		showDialog(T("|_Default|"));
// 		
// 		if (_kCurrentGroup.name()!="")
// 		{
// 			Group gr = _kCurrentGroup;	
// 			Element el = gr.elementLinked();
// 			if (el.bIsValid())
// 				_Element.append(el);
// 			else
// 				eraseInstance();
// 		}
// 		else
// 			eraseInstance();
// 		
// 		
// 		return;
// 	}	
// // end on insert
// 
// 
// // standards
// 	if (_Element.length()<1)
// 		return;
// 
// // assign to layer
// 	String layerName = "VP~HSBEL" + _Element[0].number()+"~";
// 	assignToLayer(layerName);
// 
// 	
// // assign block and/or load it into dwg
// 	Block bl;
// 	if (_BlockNames.find(sBlockName)>-1)	
// 		bl = Block(sBlockName);
// 	else
// 		bl = Block(_kPathHsbCompany + "\\block\\" + sBlockName + ".dwg");		
// 		
// // display if the assignment was successful
// 	Display dp(1);
// 	if (_BlockNames.find(sBlockName)>-1)		
// 		dp.draw(bl,_Pt0,_XW*dScale,_YW*dScale,_ZW*dScale);
// 	else
// 	{
// 		dp.textHeight(U(10));
// 		dp.draw(T("|Invalid Block Name|"),_Pt0,_XW,_YW,-1,-1);	
// 	}							
#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`($`G`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HKDKSQ7?6^H7=M'90NL#[=[2;?
MI4*^+=4^\;&T<>BS\UP/,J";6OW,[UEN(:OI]Z.SHKBF\97[*66RMT5<9WR9
M)R0.`#[_`*5I:WXAN]*U".WAM8Y@\>_);:1CK5+,*#BY7=E;H^HGEU=24&E=
MWZKH='17%'QCJ0X-C:YQG_7U+#XRNU.ZXTT&,?>:"0-@5*S/#M[O[F4\LQ*6
MR^]'8457LKV#4+5+FW?=&_0U8KNC)25UL<$HN+L]PHHK.UG5XM(LFF;#2GB.
M/NQJ9SC3BY2>B*ITY5)*$5=LT:*Q/#^N2:S]H$D`A,1`V]^:VZ5*K&K!3ALQ
MU:4J4W">Z"BBBM#,**SM7UFVT>V\R8[I&XCC7[S&N7?QO?+*1]DM5&<!'EPP
M^M<E?'4*$N6;U.RA@:]>/-!:'<T5@:+XE349OLMU$+>ZQE5W95Q[&KNL:U;Z
M/;AY<O*W$<2]6-7'%4I4_:IZ&<L+5C4]DXZFE17#-XXOA*5^QVHY^X9?F_\`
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
LH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/_]DH
`

#End
