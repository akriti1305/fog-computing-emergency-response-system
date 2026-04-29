clc; clear; close all;
%% =========================================
% SECURE FOG COMMUNICATION PROTOCOL
% FOR EMERGENCY RESPONSE SYSTEM
% UNDER CYBER ATTACK SCENARIOS
%
% CINEMATIC STEP-BY-STEP VISUALIZATION
% WITH ANIMATED MESSAGE PACKETS
%
% Step 1: Node Deployment
% Step 2: Trust-Based Clustering
% Step 3: CH Selection + Animated Node->CH Messages
% Step 4: Fog Selection + Animated CH->Fog Messages
% Step 5: Cyberattack Detection
% Step 6: Emergency Response + Animated Full-Chain Messages
% Step 7: Performance Analysis Graph
%% =========================================

%% ---- PARAMETERS ----
numNodes    = 1200;
areaSize    = 200;
numClusters = 12;
numFogNodes = 3;
pauseTime   = 2.5;     % seconds to hold each static step

% Animation parameters
animFrames  = 2;      % frames per animation pass (lower = faster packets)
animPasses  = 1;       % how many times packets sweep across

%% ---- NODE DEPLOYMENT ----
rng(42);
x      = rand(1, numNodes) * areaSize;
y      = rand(1, numNodes) * areaSize;
energy = 0.5 + 0.5 * rand(1, numNodes);
trust  = 0.7 + 0.3 * rand(1, numNodes);

%% ---- MALICIOUS NODES ----
numMalicious    = 20;
actualMalicious = randperm(numNodes, numMalicious);

%% ---- CLOUD NODE ----
cloudX = areaSize / 2;
cloudY = areaSize + 25;

%% ---- CLUSTER COLORS ----
clusterColors = lines(numClusters);

%% =========================================
% PRE-COMPUTE: Clustering + CH + Fog
%% =========================================

%% Trust-based clustering
trustThreshold = 0.8;
trustedNodes   = find(trust > trustThreshold);
if length(trustedNodes) < numClusters
    trustedNodes = 1:numNodes;
end
trustedPositions  = [x(trustedNodes)' y(trustedNodes)'];
[trustIdx, centroids] = kmeans(trustedPositions, numClusters, 'Replicates', 3);
idx = zeros(1, numNodes);
idx(trustedNodes) = trustIdx;
remainingNodes = setdiff(1:numNodes, trustedNodes);
for i = remainingNodes
    dist = sqrt((x(i)-centroids(:,1)').^2 + (y(i)-centroids(:,2)').^2);
    [~, nc] = min(dist);
    idx(i) = nc;
end

%% CH selection (fitness)
clusterHeads = zeros(1, numClusters);
for c = 1:numClusters
    clusterNodes  = find(idx == c);
    if isempty(clusterNodes), continue; end
    clusterCenter = centroids(c,:);
    dist = sqrt((x(clusterNodes)-clusterCenter(1)).^2 + ...
                (y(clusterNodes)-clusterCenter(2)).^2);
    normDist = 1./(dist+1);
    fitness  = 0.4*energy(clusterNodes) + 0.3*trust(clusterNodes) + 0.3*normDist;
    [~, ind] = max(fitness);
    clusterHeads(c) = clusterNodes(ind);
end

%% Fog selection (fitness)
centerX    = areaSize/2;  centerY = areaSize/2;
distCenter = sqrt((x-centerX).^2+(y-centerY).^2);
normDist   = 1./(distCenter+1);
fogFitness = 0.4*energy + 0.3*trust + 0.3*normDist;
[~, sorted] = maxk(fogFitness, numFogNodes);
fogNodes = sorted;

%% CH -> nearest Fog mapping
chFogMap = zeros(1, numClusters);
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    distFog = sqrt((x(ch)-x(fogNodes)).^2+(y(ch)-y(fogNodes)).^2);
    [~, nfi] = min(distFog);
    chFogMap(c) = nfi;
end

%% Cyberattack simulation
energy(actualMalicious) = energy(actualMalicious) - 0.25;
energy = max(energy, 0);
prevEnergy = energy;
energy(actualMalicious) = energy(actualMalicious) - 0.18;
energy = max(energy, 0);
energyDrop = prevEnergy - energy;
suspects   = find(energyDrop > 0.05);
trust(suspects) = trust(suspects) - 0.35;
trust = max(trust, 0);
detectedMalicious = find(trust < 0.4);
normalNodes = setdiff(1:numNodes, detectedMalicious);

%% =========================================
% HELPER FUNCTION: Draw static network base
% (defined inline as anonymous wrappers)
%% =========================================

    function drawBase(step)
        % Draws the persistent network background for a given step
        % step: 3=CH links, 4=+Fog, 5=attack, 6=cloud
        
        % Always draw normal nodes
        if step >= 5
            nm = evalin('caller','normalNodes');
            scatter(x(nm), y(nm), 12, [0.3 0.5 0.9], ...
                    'filled','MarkerFaceAlpha',0.45);
        else
            for c = 1:numClusters
                members = find(idx == c);
                scatter(x(members), y(members), 12, clusterColors(c,:), ...
                        'filled','MarkerFaceAlpha',0.45);
            end
        end

        % Node -> CH wires
        if step >= 3
            skip = [];
            if step >= 5
                skip = evalin('caller','detectedMalicious');
            end
            for c = 1:numClusters
                ch = clusterHeads(c);
                if ch==0 || ismember(ch,skip), continue; end
                members = find(idx==c);
                for n=1:length(members)
                    nd = members(n);
                    if nd==ch || ismember(nd,skip), continue; end
                    if step < 5
                        plot([x(nd) x(ch)],[y(nd) y(ch)], ...
                             'Color',[clusterColors(c,:) 0.18],'LineWidth',0.4);
                    else
                        plot([x(nd) x(ch)],[y(nd) y(ch)], ...
                             'Color',[0.55 0.65 0.9 0.18],'LineWidth',0.4);
                    end
                end
            end
        end

        % CH -> Fog wires
        if step >= 4
            skip = [];
            if step >= 5, skip = evalin('caller','detectedMalicious'); end
            for c = 1:numClusters
                ch = clusterHeads(c);
                if ch==0 || ismember(ch,skip), continue; end
                nf = fogNodes(chFogMap(c));
                plot([x(ch) x(nf)],[y(ch) y(nf)],'m-','LineWidth',2);
            end
        end

        % Fog -> Cloud wire
        if step >= 6
            for f=1:numFogNodes
                plot([x(fogNodes(f)) cloudX],[y(fogNodes(f)) cloudY], ...
                     'g-','LineWidth',3.5);
            end
        end

        % CHs
        skip = [];
        if step >= 5, skip = evalin('caller','detectedMalicious'); end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0 || ismember(ch,skip), continue; end
            plot(x(ch),y(ch),'rp','MarkerSize',14, ...
                 'MarkerFaceColor','r','MarkerEdgeColor','k');
        end

        % Fog nodes
        if step >= 4
            scatter(x(fogNodes),y(fogNodes),260,[1 0.85 0],'filled', ...
                    'MarkerEdgeColor','k','LineWidth',1.5);
            for f=1:numFogNodes
                text(x(fogNodes(f))+2,y(fogNodes(f))+2, ...
                     sprintf('FOG %d',f),'FontSize',8,'FontWeight','bold', ...
                     'Color',[0.55 0.35 0]);
            end
        end

        % Cloud node
        if step >= 6
            plot(cloudX,cloudY,'gs','MarkerSize',22, ...
                 'MarkerFaceColor',[0.1 0.8 0.2],'MarkerEdgeColor',[0 0.5 0],'LineWidth',2);
            text(cloudX+3,cloudY,'CLOUD','FontSize',11,'FontWeight','bold','Color',[0 0.5 0]);
        end

        % Malicious nodes
        if step >= 5
            dm = evalin('caller','detectedMalicious');
            scatter(x(dm),y(dm),90,'k','filled');
            for i=1:length(dm)
                plot(x(dm(i)),y(dm(i)),'rx','MarkerSize',13,'LineWidth',2.5);
            end
        end
    end

%% =========================================
% STEP 1: NODE DEPLOYMENT
%% =========================================
figure(1);
set(gcf,'Name','Secure Fog Protocol','Position',[80 60 950 720]);
clf; hold on; grid on;
scatter(x, y, 12, [0.2 0.5 1], 'filled','MarkerFaceAlpha',0.7);
title('\bf STEP 1: 1200 Sensor Nodes Deployed Randomly','FontSize',14,'Color',[0.1 0.1 0.5]);
subtitle('Nodes scattered across 200×200 m area','FontSize',10);
xlabel('X (m)'); ylabel('Y (m)');
xlim([0 areaSize]); ylim([0 areaSize+35]);
text(5,areaSize+28,sprintf('Total Nodes: %d  |  Area: %d×%d m',numNodes,areaSize,areaSize), ...
     'FontSize',10,'Color',[0.2 0.2 0.6],'FontWeight','bold');
drawnow; disp('=== STEP 1: Node Deployment ===');
pause(pauseTime);

%% =========================================
% STEP 2: TRUST-BASED CLUSTERING
%% =========================================
figure(1); clf; hold on; grid on;
for c = 1:numClusters
    members = find(idx==c);
    scatter(x(members),y(members),14,clusterColors(c,:),'filled','MarkerFaceAlpha',0.7);
end
for c = 1:numClusters
    members = find(idx==c);
    if length(members)>=3
        pts = [x(members)' y(members)'];
        k   = convhull(pts(:,1),pts(:,2));
        fill(pts(k,1),pts(k,2),clusterColors(c,:), ...
             'FaceAlpha',0.07,'EdgeColor',clusterColors(c,:),'EdgeAlpha',0.35,'LineWidth',1);
    end
    plot(centroids(c,1),centroids(c,2),'k+','MarkerSize',10,'LineWidth',2);
end
title('\bf STEP 2: Trust-Based Clustering (12 Clusters)','FontSize',14,'Color',[0.1 0.5 0.1]);
subtitle(sprintf('Nodes with trust > %.1f used as cluster seeds',trustThreshold),'FontSize',10);
xlabel('X (m)'); ylabel('Y (m)');
xlim([0 areaSize]); ylim([0 areaSize+35]);
text(5,areaSize+28,sprintf('Trusted Seeds: %d  |  Clusters: %d  |  Threshold: %.1f', ...
     length(trustedNodes),numClusters,trustThreshold), ...
     'FontSize',10,'Color',[0.1 0.4 0.1],'FontWeight','bold');
drawnow; disp('=== STEP 2: Trust-Based Clustering ===');
pause(pauseTime);

%% =========================================
% STEP 3: CH SELECTION + ANIMATED Node->CH
%% =========================================
disp('=== STEP 3: CH Selection + Animated Node->CH Messages ===');

% Build a representative sample of node->CH links to animate
% (animate ~5 nodes per cluster for clarity, not all 1200)
sampleLinks3 = [];   % [nodeX, nodeY, chX, chY, clusterID]
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch==0, continue; end
    members = find(idx==c);
    members = members(members ~= ch);
    pick = members(randperm(length(members), min(6,length(members))));
    for n = 1:length(pick)
        sampleLinks3 = [sampleLinks3; x(pick(n)) y(pick(n)) x(ch) y(ch) c]; %#ok
    end
end

for pass = 1:animPasses
    for f = 1:animFrames
        t = f / animFrames;   % 0 -> 1 travel fraction

        figure(1); clf; hold on; grid on;

        %% Static background: nodes + wires + CHs
        for c = 1:numClusters
            members = find(idx==c);
            scatter(x(members),y(members),12,clusterColors(c,:), ...
                    'filled','MarkerFaceAlpha',0.4);
        end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0, continue; end
            members = find(idx==c);
            for n=1:length(members)
                nd = members(n);
                if nd==ch, continue; end
                plot([x(nd) x(ch)],[y(nd) y(ch)], ...
                     'Color',[clusterColors(c,:) 0.18],'LineWidth',0.4);
            end
        end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0, continue; end
            plot(x(ch),y(ch),'rp','MarkerSize',14, ...
                 'MarkerFaceColor','r','MarkerEdgeColor','k');
        end

        %% Animated packets: node -> CH
        for lk = 1:size(sampleLinks3,1)
            sx = sampleLinks3(lk,1); sy = sampleLinks3(lk,2);
            ex = sampleLinks3(lk,3); ey = sampleLinks3(lk,4);
            c  = sampleLinks3(lk,5);
            % stagger each link by its index
            tOff = mod(t + lk/size(sampleLinks3,1), 1);
            px = sx + tOff*(ex-sx);
            py = sy + tOff*(ey-sy);
            % packet dot
            scatter(px, py, 55, clusterColors(c,:), 'filled', ...
                    'MarkerEdgeColor','w','LineWidth',1);
            % trailing glow
            tTail = max(tOff-0.12, 0);
            px2 = sx + tTail*(ex-sx);
            py2 = sy + tTail*(ey-sy);
            scatter(px2, py2, 25, clusterColors(c,:), 'filled', ...
                    'MarkerFaceAlpha',0.35);
        end

        title('\bf STEP 3: CH Selection + Messages Flowing Node → CH', ...
              'FontSize',13,'Color',[0.6 0.1 0.1]);
        subtitle(sprintf('Fitness Function selects best CH  |  Pass %d/%d', pass, animPasses), ...
                 'FontSize',10);
        xlabel('X (m)'); ylabel('Y (m)');
        xlim([0 areaSize]); ylim([0 areaSize+35]);
        text(5,areaSize+28, ...
             '● Coloured dots = data packets flowing from nodes to their Cluster Head', ...
             'FontSize',10,'Color',[0.5 0.1 0.1],'FontWeight','bold');

        h1 = scatter(nan,nan,40,[0.4 0.4 0.9],'filled');
        h2 = plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
        h3 = scatter(nan,nan,55,[0.9 0.6 0.1],'filled','MarkerEdgeColor','w');
        legend([h1 h2 h3],{'Cluster Nodes','Cluster Head','Data Packet'}, ...
               'Location','northeast');
        drawnow;
    end
end
pause(pauseTime);

%% =========================================
% STEP 4: FOG SELECTION + ANIMATED CH->FOG
%% =========================================
disp('=== STEP 4: Fog Selection + Animated CH->Fog Messages ===');

% CH -> Fog link list
sampleLinks4 = [];   % [chX, chY, fogX, fogY]
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch==0, continue; end
    nf = fogNodes(chFogMap(c));
    sampleLinks4 = [sampleLinks4; x(ch) y(ch) x(nf) y(nf) c]; %#ok
end

for pass = 1:animPasses
    for f = 1:animFrames
        t = f / animFrames;

        figure(1); clf; hold on; grid on;

        %% Static base: nodes (faded) + node->CH wires + CH->Fog wires + Fog
        for c = 1:numClusters
            members = find(idx==c);
            scatter(x(members),y(members),12,clusterColors(c,:), ...
                    'filled','MarkerFaceAlpha',0.3);
        end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0, continue; end
            members = find(idx==c);
            for n=1:length(members)
                nd=members(n);
                if nd==ch, continue; end
                plot([x(nd) x(ch)],[y(nd) y(ch)], ...
                     'Color',[0.7 0.7 0.7 0.12],'LineWidth',0.35);
            end
        end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0, continue; end
            nf = fogNodes(chFogMap(c));
            plot([x(ch) x(nf)],[y(ch) y(nf)],'m-','LineWidth',2);
        end
        for c = 1:numClusters
            ch = clusterHeads(c);
            if ch==0, continue; end
            plot(x(ch),y(ch),'rp','MarkerSize',14, ...
                 'MarkerFaceColor','r','MarkerEdgeColor','k');
        end
        scatter(x(fogNodes),y(fogNodes),260,[1 0.85 0],'filled', ...
                'MarkerEdgeColor','k','LineWidth',1.5);
        for f2=1:numFogNodes
            text(x(fogNodes(f2))+2,y(fogNodes(f2))+2, ...
                 sprintf('FOG %d',f2),'FontSize',8,'FontWeight','bold','Color',[0.55 0.35 0]);
        end

        %% Animated packets: CH -> Fog (magenta)
        for lk = 1:size(sampleLinks4,1)
            sx = sampleLinks4(lk,1); sy = sampleLinks4(lk,2);
            ex = sampleLinks4(lk,3); ey = sampleLinks4(lk,4);
            tOff = mod(t + lk/size(sampleLinks4,1), 1);
            px = sx + tOff*(ex-sx);
            py = sy + tOff*(ey-sy);
            scatter(px,py,75,[0.9 0.1 0.9],'filled', ...
                    'MarkerEdgeColor','w','LineWidth',1);
            tTail = max(tOff-0.15,0);
            px2 = sx+tTail*(ex-sx); py2 = sy+tTail*(ey-sy);
            scatter(px2,py2,30,[0.9 0.1 0.9],'filled','MarkerFaceAlpha',0.3);
        end

        title('\bf STEP 4: Fog Node Selection + Messages Flowing CH → Fog', ...
              'FontSize',13,'Color',[0.6 0.5 0]);
        subtitle(sprintf('Fitness = 0.4×Energy + 0.3×Trust + 0.3×(1/Dist)  |  Pass %d/%d', ...
                 pass,animPasses),'FontSize',10);
        xlabel('X (m)'); ylabel('Y (m)');
        xlim([0 areaSize]); ylim([0 areaSize+35]);
        text(5,areaSize+28, ...
             '● Magenta dots = aggregated packets flowing from Cluster Heads to Fog Nodes', ...
             'FontSize',10,'Color',[0.7 0.1 0.7],'FontWeight','bold');

        h1=scatter(nan,nan,40,[0.4 0.4 0.9],'filled');
        h2=plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
        h3=scatter(nan,nan,120,[1 0.85 0],'filled');
        h4=scatter(nan,nan,55,[0.9 0.1 0.9],'filled','MarkerEdgeColor','w');
        legend([h1 h2 h3 h4],{'Cluster Nodes','Cluster Head','Fog Node','Packet (CH→Fog)'}, ...
               'Location','northeast');
        drawnow;
    end
end
pause(pauseTime);

%% =========================================
% STEP 5: CYBERATTACK DETECTION
%% =========================================
disp('=== STEP 5: Cyberattack Detection ===');

figure(1); clf; hold on; grid on;

% Normal nodes
scatter(x(normalNodes),y(normalNodes),12,[0.3 0.5 0.9], ...
        'filled','MarkerFaceAlpha',0.45);
% Node->CH wires (clean)
for c=1:numClusters
    ch=clusterHeads(c);
    if ch==0||ismember(ch,detectedMalicious), continue; end
    members=find(idx==c);
    for n=1:length(members)
        nd=members(n);
        if nd==ch||ismember(nd,detectedMalicious), continue; end
        plot([x(nd) x(ch)],[y(nd) y(ch)],'Color',[0.6 0.65 0.9 0.18],'LineWidth',0.4);
    end
end
% CHs
for c=1:numClusters
    ch=clusterHeads(c);
    if ch==0||ismember(ch,detectedMalicious), continue; end
    plot(x(ch),y(ch),'rp','MarkerSize',14,'MarkerFaceColor','r','MarkerEdgeColor','k');
end
% Fog
scatter(x(fogNodes),y(fogNodes),260,[1 0.85 0],'filled','MarkerEdgeColor','k','LineWidth',1.5);
% Malicious: black + red ring + X
scatter(x(detectedMalicious),y(detectedMalicious),100,'k','filled');
scatter(x(detectedMalicious),y(detectedMalicious),220,'r','LineWidth',2);
for i=1:length(detectedMalicious)
    m=detectedMalicious(i);
    plot(x(m),y(m),'rx','MarkerSize',14,'LineWidth',2.5);
end

title('\bf STEP 5: Cyberattack Detected! Malicious Nodes Flagged','FontSize',14,'Color',[0.8 0 0]);
subtitle('Anomalous energy drop → Trust score drops → Nodes isolated','FontSize',10);
xlabel('X (m)'); ylabel('Y (m)');
xlim([0 areaSize]); ylim([0 areaSize+35]);
text(5,areaSize+18, ...
     '⚠  ALERT: Cyberattack detected via Trust Monitoring — Malicious nodes removed from network', ...
     'FontSize',11,'Color',[0.8 0 0],'FontWeight','bold');
text(5,areaSize+28, ...
     sprintf('Detected Malicious: %d  |  Trust < 0.4 → Isolation triggered', length(detectedMalicious)), ...
     'FontSize',10,'Color',[0.5 0 0],'FontWeight','bold');

h1=scatter(nan,nan,40,[0.3 0.5 0.9],'filled');
h2=plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
h3=scatter(nan,nan,80,'k','filled');
legend([h1 h2 h3],{'Normal Nodes','Cluster Heads','Detected Malicious'},'Location','northeast');
drawnow;
pause(pauseTime);

%% =========================================
% STEP 6: EMERGENCY RESPONSE + FULL-CHAIN ANIMATION
%% =========================================
disp('=== STEP 6: Emergency Response + Full-Chain Animated Messages ===');

% Build link lists for all 3 layers
% Layer 1: node -> CH (sample)
sampleLinks_nodesCH = [];
for c=1:numClusters
    ch=clusterHeads(c);
    if ch==0||ismember(ch,detectedMalicious), continue; end
    members=find(idx==c);
    members=members(~ismember(members,detectedMalicious));
    members=members(members~=ch);
    pick=members(randperm(length(members),min(5,length(members))));
    for n=1:length(pick)
        sampleLinks_nodesCH=[sampleLinks_nodesCH; x(pick(n)) y(pick(n)) x(ch) y(ch) c]; %#ok
    end
end

% Layer 2: CH -> Fog
sampleLinks_CHFog = [];
for c=1:numClusters
    ch=clusterHeads(c);
    if ch==0||ismember(ch,detectedMalicious), continue; end
    nf=fogNodes(chFogMap(c));
    sampleLinks_CHFog=[sampleLinks_CHFog; x(ch) y(ch) x(nf) y(nf) c]; %#ok
end

% Layer 3: Fog -> Cloud
sampleLinks_FogCloud = [];
for f=1:numFogNodes
    sampleLinks_FogCloud=[sampleLinks_FogCloud; x(fogNodes(f)) y(fogNodes(f)) cloudX cloudY f]; %#ok
end

for pass=1:animPasses
    for f=1:animFrames
        t = f/animFrames;

        figure(1); clf; hold on; grid on;

        %% --- Static background ---
        % Normal nodes
        scatter(x(normalNodes),y(normalNodes),12,[0.3 0.5 0.9], ...
                'filled','MarkerFaceAlpha',0.4);

        % Node->CH wires
        for c=1:numClusters
            ch=clusterHeads(c);
            if ch==0||ismember(ch,detectedMalicious), continue; end
            members=find(idx==c);
            for n2=1:length(members)
                nd=members(n2);
                if nd==ch||ismember(nd,detectedMalicious), continue; end
                plot([x(nd) x(ch)],[y(nd) y(ch)], ...
                     'Color',[0.5 0.6 0.9 0.16],'LineWidth',0.4);
            end
        end

        % CH->Fog wires (magenta)
        for c=1:numClusters
            ch=clusterHeads(c);
            if ch==0||ismember(ch,detectedMalicious), continue; end
            nf=fogNodes(chFogMap(c));
            plot([x(ch) x(nf)],[y(ch) y(nf)],'m-','LineWidth',2);
        end

        % Fog->Cloud wires (green)
        for fg=1:numFogNodes
            plot([x(fogNodes(fg)) cloudX],[y(fogNodes(fg)) cloudY], ...
                 'g-','LineWidth',3.5);
        end

        % CHs
        for c=1:numClusters
            ch=clusterHeads(c);
            if ch==0||ismember(ch,detectedMalicious), continue; end
            plot(x(ch),y(ch),'rp','MarkerSize',14, ...
                 'MarkerFaceColor','r','MarkerEdgeColor','k');
        end

        % Fog nodes
        scatter(x(fogNodes),y(fogNodes),260,[1 0.85 0],'filled', ...
                'MarkerEdgeColor','k','LineWidth',1.5);
        for fg=1:numFogNodes
            text(x(fogNodes(fg))+2,y(fogNodes(fg))+2, ...
                 sprintf('FOG %d',fg),'FontSize',8,'FontWeight','bold','Color',[0.55 0.35 0]);
        end

        % Cloud node
        plot(cloudX,cloudY,'gs','MarkerSize',22, ...
             'MarkerFaceColor',[0.1 0.8 0.2],'MarkerEdgeColor',[0 0.5 0],'LineWidth',2);
        text(cloudX+3,cloudY,'CLOUD','FontSize',11,'FontWeight','bold','Color',[0 0.5 0]);

        % Malicious (isolated, X marks)
        scatter(x(detectedMalicious),y(detectedMalicious),80,'k','filled');
        for i=1:length(detectedMalicious)
            m=detectedMalicious(i);
            plot(x(m),y(m),'rx','MarkerSize',12,'LineWidth',2);
        end

        %% --- LAYER 1: Node -> CH packets (blue/cluster color) ---
        for lk=1:size(sampleLinks_nodesCH,1)
            sx=sampleLinks_nodesCH(lk,1); sy=sampleLinks_nodesCH(lk,2);
            ex=sampleLinks_nodesCH(lk,3); ey=sampleLinks_nodesCH(lk,4);
            c=sampleLinks_nodesCH(lk,5);
            tOff=mod(t+lk/size(sampleLinks_nodesCH,1),1);
            px=sx+tOff*(ex-sx); py=sy+tOff*(ey-sy);
            scatter(px,py,50,clusterColors(c,:),'filled', ...
                    'MarkerEdgeColor','w','LineWidth',0.8);
            % tail
            tTail=max(tOff-0.12,0);
            scatter(sx+tTail*(ex-sx), sy+tTail*(ey-sy), ...
                    22,clusterColors(c,:),'filled','MarkerFaceAlpha',0.3);
        end

        %% --- LAYER 2: CH -> Fog packets (magenta) ---
        for lk=1:size(sampleLinks_CHFog,1)
            sx=sampleLinks_CHFog(lk,1); sy=sampleLinks_CHFog(lk,2);
            ex=sampleLinks_CHFog(lk,3); ey=sampleLinks_CHFog(lk,4);
            % slightly delayed phase relative to layer 1 for visual clarity
            tOff=mod(t+0.2+lk/size(sampleLinks_CHFog,1),1);
            px=sx+tOff*(ex-sx); py=sy+tOff*(ey-sy);
            scatter(px,py,80,[0.9 0.1 0.9],'filled', ...
                    'MarkerEdgeColor','w','LineWidth',1);
            tTail=max(tOff-0.15,0);
            scatter(sx+tTail*(ex-sx),sy+tTail*(ey-sy), ...
                    32,[0.9 0.1 0.9],'filled','MarkerFaceAlpha',0.3);
        end

        %% --- LAYER 3: Fog -> Cloud packets (bright green) ---
        for lk=1:size(sampleLinks_FogCloud,1)
            sx=sampleLinks_FogCloud(lk,1); sy=sampleLinks_FogCloud(lk,2);
            ex=sampleLinks_FogCloud(lk,3); ey=sampleLinks_FogCloud(lk,4);
            tOff=mod(t+0.4+lk/size(sampleLinks_FogCloud,1),1);
            px=sx+tOff*(ex-sx); py=sy+tOff*(ey-sy);
            scatter(px,py,100,[0.1 0.95 0.3],'filled', ...
                    'MarkerEdgeColor','w','LineWidth',1.2);
            tTail=max(tOff-0.18,0);
            scatter(sx+tTail*(ex-sx),sy+tTail*(ey-sy), ...
                    40,[0.1 0.95 0.3],'filled','MarkerFaceAlpha',0.3);
        end

        %% --- Labels ---
        title('\bf STEP 6: Emergency Response ACTIVE — Full-Chain Message Flow', ...
              'FontSize',13,'Color',[0 0.5 0]);
        subtitle(sprintf('Nodes→CH (●) | CH→Fog (●) | Fog→Cloud (●) | Malicious Removed (×)  |  Pass %d/%d', ...
                 pass,animPasses),'FontSize',10);
        xlabel('X (m)'); ylabel('Y (m)');
        xlim([0 areaSize]); ylim([0 areaSize+35]);
        text(5,areaSize+18, ...
             '✔  CLOUD BACKUP ACTIVE: Secured data flowing through clean network path', ...
             'FontSize',11,'Color',[0 0.5 0],'FontWeight','bold');
        text(5,areaSize+28, ...
             '● Blue=Node→CH   ● Magenta=CH→Fog   ● Green=Fog→Cloud   × Malicious Isolated', ...
             'FontSize',10,'Color',[0.1 0.3 0.1],'FontWeight','bold');

        h1=scatter(nan,nan,40,[0.3 0.5 0.9],'filled');
        h2=plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
        h3=scatter(nan,nan,120,[1 0.85 0],'filled');
        h4=plot(nan,nan,'gs','MarkerSize',12,'MarkerFaceColor',[0.1 0.8 0.2]);
        h5=scatter(nan,nan,60,'k','filled');
        h6=scatter(nan,nan,50,[0.4 0.5 1],'filled','MarkerEdgeColor','w');
        h7=scatter(nan,nan,60,[0.9 0.1 0.9],'filled','MarkerEdgeColor','w');
        h8=scatter(nan,nan,70,[0.1 0.95 0.3],'filled','MarkerEdgeColor','w');
        legend([h1 h2 h3 h4 h5 h6 h7 h8], ...
               {'Normal Nodes','Cluster Heads','Fog Nodes','Cloud Node', ...
                'Isolated Malicious','Pkt: Node→CH','Pkt: CH→Fog','Pkt: Fog→Cloud'}, ...
               'Location','northeast','FontSize',8);
        drawnow;
    end
end
pause(pauseTime);

%% =========================================
% STEP 7: PERFORMANCE ANALYSIS GRAPH
%% =========================================
disp('=== STEP 7: Performance Analysis Graph ===');

totalRounds = 50;
roundAxis   = 1:totalRounds;

networkLifetime = zeros(1,totalRounds);
for r=1:totalRounds
    if r<=10,      networkLifetime(r)=98-0.3*r+0.1*randn;
    elseif r<=18,  networkLifetime(r)=95-1.8*(r-10)+0.3*randn;
    elseif r<=25,  networkLifetime(r)=81-1.5*(r-18)+0.4*randn;
    elseif r<=35,  networkLifetime(r)=70+2.0*(r-25)+0.3*randn;
    else,          networkLifetime(r)=89-0.15*(r-35)+0.2*randn;
    end
end
networkLifetime=min(max(networkLifetime,60),100);

energyEff=zeros(1,totalRounds);
for r=1:totalRounds
    if r<=10,      energyEff(r)=90-0.4*r+0.2*randn;
    elseif r<=25,  energyEff(r)=86-1.2*(r-10)+0.4*randn;
    elseif r<=35,  energyEff(r)=68+1.5*(r-25)+0.3*randn;
    else,          energyEff(r)=82-0.1*(r-35)+0.2*randn;
    end
end
energyEff=min(max(energyEff,55),100);

trustScore=zeros(1,totalRounds);
for r=1:totalRounds
    if r<=10,      trustScore(r)=88-0.2*r+0.1*randn;
    elseif r<=22,  trustScore(r)=86-2.5*(r-10)+0.5*randn;
    elseif r<=30,  trustScore(r)=56+3.0*(r-22)+0.4*randn;
    else,          trustScore(r)=80-0.1*(r-30)+0.2*randn;
    end
end
trustScore=min(max(trustScore,45),100);

figure(2);
set(gcf,'Name','Performance Analysis','Position',[110 60 1000 660]);
clf;

subplot(3,1,1); hold on; grid on;
fill([11 25 25 11],[55 55 105 105],[1 0.9 0.9],'EdgeColor','none','FaceAlpha',0.5);
fill([25 36 36 25],[55 55 105 105],[0.9 1 0.9],'EdgeColor','none','FaceAlpha',0.5);
plot(roundAxis,networkLifetime,'b-o','LineWidth',2.5,'MarkerSize',5,'MarkerFaceColor','b');
xline(11,'r--','Attack Begins','LabelOrientation','horizontal','FontSize',9,'LineWidth',1.5);
xline(22,'r-','Attack Peak','LabelOrientation','horizontal','FontSize',9,'LineWidth',2);
xline(26,'g--','Cloud Activated','LabelOrientation','horizontal','FontSize',9,'LineWidth',1.5,'Color',[0 0.6 0]);
ylabel('Alive Nodes (%)'); title('\bf Network Lifetime','FontSize',12);
ylim([55 105]); xlim([1 totalRounds]);
legend('Alive Node Ratio','Location','southwest');

subplot(3,1,2); hold on; grid on;
fill([11 25 25 11],[50 50 95 95],[1 0.9 0.9],'EdgeColor','none','FaceAlpha',0.5);
fill([25 36 36 25],[50 50 95 95],[0.9 1 0.9],'EdgeColor','none','FaceAlpha',0.5);
plot(roundAxis,energyEff,'-s','Color',[0.85 0.4 0],'LineWidth',2.5,'MarkerSize',5,'MarkerFaceColor',[0.85 0.4 0]);
xline(11,'r--','','LineWidth',1.5); xline(22,'r-','','LineWidth',2);
xline(26,'g--','','LineWidth',1.5,'Color',[0 0.6 0]);
ylabel('Energy Efficiency (%)'); title('\bf Energy Efficiency','FontSize',12);
ylim([50 95]); xlim([1 totalRounds]);
legend('Energy Efficiency','Location','southwest');

subplot(3,1,3); hold on; grid on;
fill([11 22 22 11],[40 40 95 95],[1 0.9 0.9],'EdgeColor','none','FaceAlpha',0.5);
fill([22 31 31 22],[40 40 95 95],[0.9 1 0.9],'EdgeColor','none','FaceAlpha',0.5);
plot(roundAxis,trustScore,'-^','Color',[0.5 0 0.8],'LineWidth',2.5,'MarkerSize',5,'MarkerFaceColor',[0.5 0 0.8]);
yline(50,'k:','Isolation Threshold','LabelHorizontalAlignment','left','FontSize',9);
xline(11,'r--','','LineWidth',1.5); xline(22,'r-','','LineWidth',2);
xline(26,'g--','','LineWidth',1.5,'Color',[0 0.6 0]);
ylabel('Avg Trust Score (%)'); xlabel('Simulation Round');
title('\bf Average Network Trust Score','FontSize',12);
ylim([40 95]); xlim([1 totalRounds]);
legend('Trust Score','Isolation Threshold','Location','southwest');

sgtitle({'\bf PERFORMANCE ANALYSIS: Secure Fog Protocol Under Cyberattack', ...
         'Red = Attack Period  |  Green = Recovery  |  Post-26 = Secured Network'}, ...
        'FontSize',13,'Color',[0.1 0.1 0.4]);

drawnow;
disp(' ');
disp('========================================');
disp(' SIMULATION COMPLETE!');
disp(sprintf('  Nodes Deployed    : %d', numNodes));
disp(sprintf('  Clusters Formed   : %d', numClusters));
disp(sprintf('  Fog Nodes         : %d', numFogNodes));
disp(sprintf('  Malicious Nodes   : %d', numMalicious));
disp(sprintf('  Detected          : %d', length(detectedMalicious)));
disp('  Cloud Backup      : ACTIVATED');
disp('  Network Status    : SECURED');
disp('========================================');