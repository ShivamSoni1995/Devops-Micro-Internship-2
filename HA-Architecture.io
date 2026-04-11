<mxfile host="app.diagrams.net" modified="2026-02-19T00:00:00.000Z" agent="codex" version="24.7.17">
  <diagram id="ha-arch-clean" name="Page-1">
    <mxGraphModel dx="1362" dy="768" grid="1" gridSize="10" guides="1" tooltips="1" connect="1" arrows="1" fold="1" page="1" pageScale="1" pageWidth="1600" pageHeight="1000" math="0" shadow="0">
      <root>
        <mxCell id="0"/>
        <mxCell id="1" parent="0"/>
        <mxCell id="t1" value="High Availability Two-Tier Architecture (AWS)" style="text;html=1;strokeColor=none;fillColor=none;align=left;verticalAlign=middle;fontSize=20;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="30" y="15" width="700" height="35" as="geometry"/>
        </mxCell>
        <mxCell id="internet" value="Internet / Users" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#1d4ed8;fillColor=#dbeafe;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="680" y="60" width="220" height="60" as="geometry"/>
        </mxCell>
        <mxCell id="vpc" value="VPC 10.0.0.0/16" style="rounded=1;whiteSpace=wrap;html=1;strokeWidth=2;strokeColor=#111827;fillColor=#f8fafc;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="40" y="140" width="1520" height="820" as="geometry"/>
        </mxCell>
        <mxCell id="igw" value="Internet Gateway (IGW)" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#1d4ed8;fillColor=#bfdbfe;" vertex="1" parent="1">
          <mxGeometry x="680" y="170" width="240" height="60" as="geometry"/>
        </mxCell>
        <mxCell id="alb" value="Application Load Balancer (Public)&#xa;Listener: HTTP 80" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0f766e;fillColor=#99f6e4;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="620" y="260" width="360" height="80" as="geometry"/>
        </mxCell>
        <mxCell id="azA" value="AZ-a" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#334155;fillColor=#f1f5f9;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="90" y="370" width="700" height="540" as="geometry"/>
        </mxCell>
        <mxCell id="azB" value="AZ-b" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#334155;fillColor=#f1f5f9;fontStyle=1;" vertex="1" parent="1">
          <mxGeometry x="810" y="370" width="700" height="540" as="geometry"/>
        </mxCell>
        <mxCell id="pubA" value="Public Subnet&#xa;10.0.1.0/24" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0f766e;fillColor=#ccfbf1;" vertex="1" parent="1">
          <mxGeometry x="130" y="420" width="620" height="180" as="geometry"/>
        </mxCell>
        <mxCell id="pubB" value="Public Subnet&#xa;10.0.2.0/24" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0f766e;fillColor=#ccfbf1;" vertex="1" parent="1">
          <mxGeometry x="850" y="420" width="620" height="180" as="geometry"/>
        </mxCell>
        <mxCell id="ec2a" value="EC2 Web Instance (ASG)" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0f766e;fillColor=#ffffff;" vertex="1" parent="1">
          <mxGeometry x="320" y="485" width="240" height="70" as="geometry"/>
        </mxCell>
        <mxCell id="ec2b" value="EC2 Web Instance (ASG)" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0f766e;fillColor=#ffffff;" vertex="1" parent="1">
          <mxGeometry x="1040" y="485" width="240" height="70" as="geometry"/>
        </mxCell>
        <mxCell id="nat" value="NAT Gateway + EIP&#xa;(in public subnet AZ-a)" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#92400e;fillColor=#fde68a;" vertex="1" parent="1">
          <mxGeometry x="130" y="620" width="300" height="90" as="geometry"/>
        </mxCell>
        <mxCell id="pubrt" value="Public Route Table&#xa;0.0.0.0/0 -&gt; IGW" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#0369a1;fillColor=#e0f2fe;" vertex="1" parent="1">
          <mxGeometry x="450" y="630" width="300" height="80" as="geometry"/>
        </mxCell>
        <mxCell id="privrt" value="Private Route Table&#xa;0.0.0.0/0 -&gt; NAT" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#9a3412;fillColor=#ffedd5;" vertex="1" parent="1">
          <mxGeometry x="850" y="630" width="300" height="80" as="geometry"/>
        </mxCell>
        <mxCell id="priA" value="Private Subnet&#xa;10.0.11.0/24" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#7c2d12;fillColor=#ffedd5;" vertex="1" parent="1">
          <mxGeometry x="130" y="730" width="620" height="160" as="geometry"/>
        </mxCell>
        <mxCell id="priB" value="Private Subnet&#xa;10.0.12.0/24" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#7c2d12;fillColor=#ffedd5;" vertex="1" parent="1">
          <mxGeometry x="850" y="730" width="620" height="160" as="geometry"/>
        </mxCell>
        <mxCell id="rdsPrimary" value="RDS Multi-AZ&#xa;Primary DB" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#7c2d12;fillColor=#ffffff;" vertex="1" parent="1">
          <mxGeometry x="320" y="770" width="240" height="80" as="geometry"/>
        </mxCell>
        <mxCell id="rdsStandby" value="RDS Multi-AZ&#xa;Standby DB" style="rounded=1;whiteSpace=wrap;html=1;strokeColor=#7c2d12;fillColor=#ffffff;" vertex="1" parent="1">
          <mxGeometry x="1040" y="770" width="240" height="80" as="geometry"/>
        </mxCell>
        <mxCell id="e1" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;orthogonalLoop=1;jettySize=auto;html=1;strokeWidth=2;strokeColor=#1d4ed8;endArrow=classic;" edge="1" parent="1" source="internet" target="igw"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e2" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#1d4ed8;endArrow=classic;" edge="1" parent="1" source="igw" target="alb"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e3" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#0f766e;endArrow=classic;" edge="1" parent="1" source="alb" target="ec2a"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e4" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#0f766e;endArrow=classic;" edge="1" parent="1" source="alb" target="ec2b"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e5" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#7c2d12;endArrow=classic;" edge="1" parent="1" source="ec2a" target="rdsPrimary"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e6" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#7c2d12;endArrow=classic;" edge="1" parent="1" source="ec2b" target="rdsPrimary"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e7" value="replication / failover" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;dashed=1;strokeColor=#7c2d12;endArrow=classic;" edge="1" parent="1" source="rdsPrimary" target="rdsStandby"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e8" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#0369a1;endArrow=classic;" edge="1" parent="1" source="pubrt" target="igw"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e9" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#9a3412;endArrow=classic;" edge="1" parent="1" source="privrt" target="nat"><mxGeometry relative="1" as="geometry"/></mxCell>
        <mxCell id="e10" value="" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeWidth=2;strokeColor=#92400e;endArrow=classic;" edge="1" parent="1" source="nat" target="igw"><mxGeometry relative="1" as="geometry"/></mxCell>
      </root>
    </mxGraphModel>
  </diagram>
</mxfile>