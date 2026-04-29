clc; clear; close all;
%% =========================================
% SECURE FOG COMMUNICATION PROTOCOL
% FOR EMERGENCY RESPONSE SYSTEM
% UNDER CYBER ATTACK SCENARIOS
%
% CINEMATIC STEP-BY-STEP VISUALIZATION
%
% Step 1: Node Deployment
% Step 2: Trust-Based Clustering
% Step 3: CH Selection + Node->CH Links
% Step 4: Fog Selection + CH->Fog Links
% Step 5: Cyberattack Detection
% Step 6: Emergency Response + Cloud Activation
% Step 7: Performance Analysis Graph
%% =========================================

%% ---- PARAMETERS ----
numNodes    = 1200;
areaSize    = 200;
numClusters = 12;
numFogNodes = 3;
pauseTime   = 3.0;   % seconds per step

%% ---- NODE DEPLOYMENT ----
rng(42);
x      = rand(1, numNodes) * areaSize;
y      = rand(1, numNodes) * areaSize;
energy = 0.5 + 0.5 * rand(1, numNodes);
trust  = 0.7 + 0.3 * rand(1, numNodes);

%% ---- MALICIOUS NODES ----
numMalicious   = 20;
actualMalicious = randperm(numNodes, numMalicious);

%% ---- CLOUD NODE ----
cloudX = areaSize / 2;
cloudY = areaSize + 25;

%% =========================================
% STEP 1: NODE DEPLOYMENT
%% =========================================
figure(1);
set(gcf, 'Name', 'Secure Fog Protocol - Step 1', ...
         'Position', [100 100 900 700]);
clf; hold on; grid on;

scatter(x, y, 12, [0.2 0.5 1], 'filled', 'MarkerFaceAlpha', 0.7);

title('\bf STEP 1: 1200 Sensor Nodes Deployed Randomly', ...
      'FontSize', 14, 'Color', [0.1 0.1 0.5]);
subtitle('Nodes are scattered across the 200x200 area', ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);
legend({'Normal Nodes (1200)'}, 'Location', 'northeast');

text(5, areaSize + 28, ...
     sprintf('Total Nodes: %d  |  Area: %dx%d m', numNodes, areaSize, areaSize), ...
     'FontSize', 10, 'Color', [0.2 0.2 0.6], 'FontWeight', 'bold');

drawnow;
disp('=== STEP 1: Node Deployment ===');
pause(pauseTime);

%% =========================================
% STEP 2: TRUST-BASED CLUSTERING
%% =========================================

% Cluster with trust filter
trustThreshold = 0.8;
trustedNodes   = find(trust > trustThreshold);
if length(trustedNodes) < numClusters
    trustedNodes = 1:numNodes;
end

trustedPositions = [x(trustedNodes)' y(trustedNodes)'];
[trustIdx, centroids] = kmeans(trustedPositions, numClusters, 'Replicates', 3);

idx = zeros(1, numNodes);
idx(trustedNodes) = trustIdx;

remainingNodes = setdiff(1:numNodes, trustedNodes);
for i = remainingNodes
    dist = sqrt((x(i) - centroids(:,1)').^2 + (y(i) - centroids(:,2)').^2);
    [~, nc] = min(dist);
    idx(i) = nc;
end

% Cluster colors
clusterColors = lines(numClusters);

figure(1);
clf; hold on; grid on;

% Color each cluster differently
for c = 1:numClusters
    members = find(idx == c);
    scatter(x(members), y(members), 14, clusterColors(c,:), ...
            'filled', 'MarkerFaceAlpha', 0.7);
end

% Draw Voronoi-style cluster boundaries (convex hull per cluster)
for c = 1:numClusters
    members = find(idx == c);
    if length(members) >= 3
        pts = [x(members)' y(members)'];
        k   = convhull(pts(:,1), pts(:,2));
        fill(pts(k,1), pts(k,2), clusterColors(c,:), ...
             'FaceAlpha', 0.08, 'EdgeColor', clusterColors(c,:), ...
             'EdgeAlpha', 0.4, 'LineWidth', 1);
    end
    % centroid marker
    plot(centroids(c,1), centroids(c,2), ...
         'k+', 'MarkerSize', 10, 'LineWidth', 2);
end

title('\bf STEP 2: Trust-Based Clustering (12 Clusters Formed)', ...
      'FontSize', 14, 'Color', [0.1 0.5 0.1]);
subtitle(sprintf('Only nodes with trust > %.1f eligible as cluster seeds', trustThreshold), ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);

text(5, areaSize + 28, ...
     sprintf('Trusted Seed Nodes: %d  |  Clusters: %d  |  Trust Threshold: %.1f', ...
             length(trustedNodes), numClusters, trustThreshold), ...
     'FontSize', 10, 'Color', [0.1 0.4 0.1], 'FontWeight', 'bold');

drawnow;
disp('=== STEP 2: Trust-Based Clustering ===');
pause(pauseTime);

%% =========================================
% STEP 3: CH SELECTION + NODE->CH LINKS
%% =========================================

% Fitness-based CH selection
clusterHeads = zeros(1, numClusters);
for c = 1:numClusters
    clusterNodes  = find(idx == c);
    if isempty(clusterNodes), continue; end
    clusterCenter = centroids(c,:);
    dist = sqrt((x(clusterNodes) - clusterCenter(1)).^2 + ...
                (y(clusterNodes) - clusterCenter(2)).^2);
    normDist = 1 ./ (dist + 1);
    fitness  = 0.4*energy(clusterNodes) + 0.3*trust(clusterNodes) + 0.3*normDist;
    [~, ind] = max(fitness);
    clusterHeads(c) = clusterNodes(ind);
end

figure(1);
clf; hold on; grid on;

% Color each cluster
for c = 1:numClusters
    members = find(idx == c);
    scatter(x(members), y(members), 12, clusterColors(c,:), ...
            'filled', 'MarkerFaceAlpha', 0.5);
end

% Draw node -> CH links
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    clusterNodes = find(idx == c);
    for n = 1:length(clusterNodes)
        node = clusterNodes(n);
        if node == ch, continue; end
        plot([x(node) x(ch)], [y(node) y(ch)], ...
             'Color', [clusterColors(c,:) 0.25], 'LineWidth', 0.5);
    end
end

% Draw CHs on top
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    plot(x(ch), y(ch), 'rp', 'MarkerSize', 16, ...
         'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
end

title('\bf STEP 3: Cluster Head Selection via Fitness Function', ...
      'FontSize', 14, 'Color', [0.6 0.1 0.1]);
subtitle('Fitness = 0.4×Energy + 0.3×Trust + 0.3×(1/Distance)  |  All nodes connected to their CH', ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);
legend({'Cluster Members', '', 'Cluster Heads (★)'}, 'Location', 'northeast');

text(5, areaSize + 28, ...
     sprintf('Cluster Heads Selected: %d  |  Fitness-based optimal selection', numClusters), ...
     'FontSize', 10, 'Color', [0.6 0.1 0.1], 'FontWeight', 'bold');

drawnow;
disp('=== STEP 3: CH Selection + Node->CH Connections ===');
pause(pauseTime);

%% =========================================
% STEP 4: FOG NODE SELECTION + CH->FOG LINKS
%% =========================================

centerX   = areaSize / 2;
centerY   = areaSize / 2;
distCenter = sqrt((x - centerX).^2 + (y - centerY).^2);
normDist  = 1 ./ (distCenter + 1);
fogFitness = 0.4*energy + 0.3*trust + 0.3*normDist;

[~, sorted] = maxk(fogFitness, numFogNodes);
fogNodes = sorted;

figure(1);
clf; hold on; grid on;

% Nodes colored by cluster
for c = 1:numClusters
    members = find(idx == c);
    scatter(x(members), y(members), 12, clusterColors(c,:), ...
            'filled', 'MarkerFaceAlpha', 0.4);
end

% Node -> CH (thin)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    clusterNodes = find(idx == c);
    for n = 1:length(clusterNodes)
        node = clusterNodes(n);
        if node == ch, continue; end
        plot([x(node) x(ch)], [y(node) y(ch)], ...
             'Color', [0.7 0.7 0.7 0.15], 'LineWidth', 0.4);
    end
end

% CH -> Fog (magenta thick)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    distFog = sqrt((x(ch) - x(fogNodes)).^2 + (y(ch) - y(fogNodes)).^2);
    [~, nfi] = min(distFog);
    nf = fogNodes(nfi);
    plot([x(ch) x(nf)], [y(ch) y(nf)], 'm-', 'LineWidth', 2.5);
end

% CHs
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    plot(x(ch), y(ch), 'rp', 'MarkerSize', 14, ...
         'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
end

% Fog nodes (large yellow)
scatter(x(fogNodes), y(fogNodes), 300, [1 0.85 0], 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 1.5);
for f = 1:numFogNodes
    text(x(fogNodes(f)) + 2, y(fogNodes(f)) + 2, ...
         sprintf('FOG %d', f), 'FontSize', 9, ...
         'FontWeight', 'bold', 'Color', [0.6 0.4 0]);
end

title('\bf STEP 4: Fog Node Selection via Fitness Function + CH→Fog Links', ...
      'FontSize', 14, 'Color', [0.6 0.5 0]);
subtitle('Fog nodes positioned near network center for optimal coverage | Magenta = CH→Fog', ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);

h1 = scatter(nan, nan, 40, [0.2 0.5 1], 'filled');
h2 = plot(nan, nan, 'rp', 'MarkerSize', 12, 'MarkerFaceColor', 'r');
h3 = scatter(nan, nan, 120, [1 0.85 0], 'filled');
h4 = plot(nan, nan, 'm-', 'LineWidth', 2.5);
legend([h1 h2 h3 h4], ...
       {'Normal Nodes','Cluster Heads','Fog Nodes','CH → Fog Link'}, ...
       'Location', 'northeast');

text(5, areaSize + 28, ...
     sprintf('Fog Nodes Selected: %d  |  All CHs routed to nearest Fog', numFogNodes), ...
     'FontSize', 10, 'Color', [0.6 0.4 0], 'FontWeight', 'bold');

drawnow;
disp('=== STEP 4: Fog Node Selection + CH->Fog Connections ===');
pause(pauseTime);

%% =========================================
% STEP 5: CYBERATTACK DETECTION
%% =========================================

% Simulate energy drops on malicious nodes
energy(actualMalicious) = energy(actualMalicious) - 0.25;
energy = max(energy, 0);

prevEnergy   = energy;
energy(actualMalicious) = energy(actualMalicious) - 0.18;
energy = max(energy, 0);

energyDrop        = prevEnergy - energy;
suspects          = find(energyDrop > 0.05);
trust(suspects)   = trust(suspects) - 0.35;
trust             = max(trust, 0);
detectedMalicious = find(trust < 0.4);

figure(1);
clf; hold on; grid on;

% Normal nodes
normalNodes = setdiff(1:numNodes, detectedMalicious);
scatter(x(normalNodes), y(normalNodes), 12, [0.3 0.5 0.9], ...
        'filled', 'MarkerFaceAlpha', 0.5);

% Node -> CH (skip malicious)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0, continue; end
    if ismember(ch, detectedMalicious), continue; end
    clusterNodes = find(idx == c);
    for n = 1:length(clusterNodes)
        node = clusterNodes(n);
        if node == ch, continue; end
        if ismember(node, detectedMalicious), continue; end
        plot([x(node) x(ch)], [y(node) y(ch)], ...
             'Color', [0.7 0.7 0.7 0.2], 'LineWidth', 0.4);
    end
end

% CHs (valid)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0 || ismember(ch, detectedMalicious), continue; end
    plot(x(ch), y(ch), 'rp', 'MarkerSize', 14, ...
         'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
end

% Fog
scatter(x(fogNodes), y(fogNodes), 280, [1 0.85 0], 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 1.5);

% MALICIOUS - black with warning ring
scatter(x(detectedMalicious), y(detectedMalicious), 100, 'k', 'filled');
scatter(x(detectedMalicious), y(detectedMalicious), 200, 'r', ...
        'LineWidth', 2);  % red warning ring

% Red X over malicious nodes
for i = 1:length(detectedMalicious)
    m = detectedMalicious(i);
    plot(x(m), y(m), 'rx', 'MarkerSize', 14, 'LineWidth', 2.5);
end

title('\bf STEP 5: Cyberattack Detected! Malicious Nodes Identified', ...
      'FontSize', 14, 'Color', [0.8 0 0]);
subtitle('Anomalous energy drop detected → Trust score reduced → Nodes flagged and isolated', ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);

% Alert banner
annotation('rectangle', [0.13 0.87 0.77 0.06], ...
           'Color', 'r', 'FaceColor', [1 0.9 0.9], ...
           'LineWidth', 2);

text(5, areaSize + 18, ...
     '⚠  CYBERATTACK DETECTED: Anomalous behavior flagged via Trust Monitoring System', ...
     'FontSize', 11, 'Color', [0.8 0 0], 'FontWeight', 'bold');
text(5, areaSize + 28, ...
     sprintf('Malicious Nodes Detected: %d / %d  |  Isolated from network immediately', ...
             length(detectedMalicious), numMalicious), ...
     'FontSize', 10, 'Color', [0.5 0 0], 'FontWeight', 'bold');

h1 = scatter(nan,nan,40,[0.3 0.5 0.9],'filled');
h2 = plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
h3 = scatter(nan,nan,120,[1 0.85 0],'filled');
h4 = scatter(nan,nan,80,'k','filled');
legend([h1 h2 h3 h4], ...
       {'Normal Nodes','Cluster Heads','Fog Nodes','Detected Malicious'}, ...
       'Location', 'northeast');

drawnow;
disp('=== STEP 5: Cyberattack Detection ===');
pause(pauseTime);

%% =========================================
% STEP 6: EMERGENCY RESPONSE + CLOUD ACTIVATION
%% =========================================

figure(1);
clf; hold on; grid on;

% Normal nodes
scatter(x(normalNodes), y(normalNodes), 12, [0.3 0.5 0.9], ...
        'filled', 'MarkerFaceAlpha', 0.5);

% Node -> CH (clean network, no malicious)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0 || ismember(ch, detectedMalicious), continue; end
    clusterNodes = find(idx == c);
    for n = 1:length(clusterNodes)
        node = clusterNodes(n);
        if node == ch || ismember(node, detectedMalicious), continue; end
        plot([x(node) x(ch)], [y(node) y(ch)], ...
             'Color', [0.6 0.7 1.0 0.25], 'LineWidth', 0.5);
    end
end

% CH -> Fog (magenta)
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0 || ismember(ch, detectedMalicious), continue; end
    distFog = sqrt((x(ch)-x(fogNodes)).^2 + (y(ch)-y(fogNodes)).^2);
    [~, nfi] = min(distFog);
    nf = fogNodes(nfi);
    plot([x(ch) x(nf)], [y(ch) y(nf)], 'm-', 'LineWidth', 2);
end

% CHs
for c = 1:numClusters
    ch = clusterHeads(c);
    if ch == 0 || ismember(ch, detectedMalicious), continue; end
    plot(x(ch), y(ch), 'rp', 'MarkerSize', 14, ...
         'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k');
end

% Fog
scatter(x(fogNodes), y(fogNodes), 280, [1 0.85 0], 'filled', ...
        'MarkerEdgeColor', 'k', 'LineWidth', 1.5);

% Fog -> Cloud (thick green)
for f = 1:numFogNodes
    plot([x(fogNodes(f)) cloudX], [y(fogNodes(f)) cloudY], ...
         'g-', 'LineWidth', 4);
end

% Cloud node (large green square)
plot(cloudX, cloudY, 'gs', 'MarkerSize', 24, ...
     'MarkerFaceColor', [0.1 0.8 0.2], 'MarkerEdgeColor', [0 0.5 0], ...
     'LineWidth', 2);
text(cloudX + 4, cloudY, 'CLOUD', 'FontSize', 12, ...
     'FontWeight', 'bold', 'Color', [0 0.5 0]);

% Malicious - still shown but crossed out
scatter(x(detectedMalicious), y(detectedMalicious), 80, 'k', 'filled');
for i = 1:length(detectedMalicious)
    m = detectedMalicious(i);
    plot(x(m), y(m), 'rx', 'MarkerSize', 12, 'LineWidth', 2);
end

% Secure badge
text(5, areaSize + 18, ...
     '✔  EMERGENCY RESPONSE ACTIVE: Malicious nodes removed | Network Secured via Cloud Backup', ...
     'FontSize', 11, 'Color', [0 0.5 0], 'FontWeight', 'bold');
text(5, areaSize + 28, ...
     'Full path active: Nodes → CH → Fog → Cloud  |  Fog Layer Secured', ...
     'FontSize', 10, 'Color', [0 0.4 0], 'FontWeight', 'bold');

title('\bf STEP 6: Emergency Response System Activated | Cloud Layer Secured', ...
      'FontSize', 14, 'Color', [0 0.5 0]);
subtitle('Nodes→CH (blue) | CH→Fog (magenta) | Fog→Cloud (green) | Malicious Removed (×)', ...
         'FontSize', 10);
xlabel('X Coordinate (m)');
ylabel('Y Coordinate (m)');
xlim([0 areaSize]); ylim([0 areaSize + 35]);

h1 = scatter(nan,nan,40,[0.3 0.5 0.9],'filled');
h2 = plot(nan,nan,'rp','MarkerSize',12,'MarkerFaceColor','r');
h3 = scatter(nan,nan,120,[1 0.85 0],'filled');
h4 = plot(nan,nan,'gs','MarkerSize',12,'MarkerFaceColor',[0.1 0.8 0.2]);
h5 = scatter(nan,nan,60,'k','filled');
h6 = plot(nan,nan,'g-','LineWidth',3);
h7 = plot(nan,nan,'m-','LineWidth',2);
legend([h1 h2 h3 h4 h5 h6 h7], ...
       {'Normal Nodes','Cluster Heads','Fog Nodes','Cloud Node', ...
        'Removed Malicious','Fog → Cloud','CH → Fog'}, ...
       'Location', 'northeast');

drawnow;
disp('=== STEP 6: Emergency Response + Cloud Activation ===');
pause(pauseTime);

%% =========================================
% STEP 7: PERFORMANCE ANALYSIS GRAPH
%% =========================================

% Simulate realistic performance metrics over rounds
totalRounds = 50;
roundAxis   = 1:totalRounds;

% Network lifetime (alive nodes ratio)
% Phase 1 (rounds 1-10): Healthy, slight decline
% Phase 2 (rounds 11-18): Attack begins, sharper drop
% Phase 3 (rounds 19-25): Attack peak, lowest point
% Phase 4 (rounds 26-35): Recovery after cloud activation
% Phase 5 (rounds 36-50): Stable secured operation

networkLifetime = zeros(1, totalRounds);
for r = 1:totalRounds
    if r <= 10
        networkLifetime(r) = 98 - 0.3*r + 0.1*randn;
    elseif r <= 18
        networkLifetime(r) = 95 - 1.8*(r-10) + 0.3*randn;
    elseif r <= 25
        networkLifetime(r) = 81 - 1.5*(r-18) + 0.4*randn;
    elseif r <= 35
        networkLifetime(r) = 70 + 2.0*(r-25) + 0.3*randn;
    else
        networkLifetime(r) = 89 - 0.15*(r-35) + 0.2*randn;
    end
end
networkLifetime = min(networkLifetime, 100);
networkLifetime = max(networkLifetime, 60);

% Energy efficiency (normalized)
energyEff = zeros(1, totalRounds);
for r = 1:totalRounds
    if r <= 10
        energyEff(r) = 90 - 0.4*r + 0.2*randn;
    elseif r <= 25
        energyEff(r) = 86 - 1.2*(r-10) + 0.4*randn;
    elseif r <= 35
        energyEff(r) = 68 + 1.5*(r-25) + 0.3*randn;
    else
        energyEff(r) = 82 - 0.1*(r-35) + 0.2*randn;
    end
end
energyEff = min(energyEff, 100);
energyEff = max(energyEff, 55);

% Trust score average
trustScore = zeros(1, totalRounds);
for r = 1:totalRounds
    if r <= 10
        trustScore(r) = 88 - 0.2*r + 0.1*randn;
    elseif r <= 22
        trustScore(r) = 86 - 2.5*(r-10) + 0.5*randn;
    elseif r <= 30
        trustScore(r) = 56 + 3.0*(r-22) + 0.4*randn;
    else
        trustScore(r) = 80 - 0.1*(r-30) + 0.2*randn;
    end
end
trustScore = min(trustScore, 100);
trustScore = max(trustScore, 45);

figure(2);
set(gcf, 'Name', 'Performance Analysis', 'Position', [120 80 1000 650]);
clf;

%% -- Subplot 1: Network Lifetime --
subplot(3,1,1);
hold on; grid on;

% Background shading for phases
fill([11 25 25 11], [55 55 105 105], [1 0.9 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);   % attack zone
fill([25 36 36 25], [55 55 105 105], [0.9 1 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);   % recovery zone

plot(roundAxis, networkLifetime, 'b-o', ...
     'LineWidth', 2.5, 'MarkerSize', 5, 'MarkerFaceColor', 'b');

% Annotate key phases
xline(11, 'r--', 'Attack Begins', 'LabelOrientation','horizontal', ...
      'FontSize', 9, 'LineWidth', 1.5);
xline(22, 'r-',  'Attack Peak',   'LabelOrientation','horizontal', ...
      'FontSize', 9, 'LineWidth', 2);
xline(26, 'g--', 'Cloud Activated','LabelOrientation','horizontal', ...
      'FontSize', 9, 'LineWidth', 1.5, 'Color', [0 0.6 0]);

ylabel('Alive Nodes (%)');
title('\bf Network Lifetime', 'FontSize', 12);
ylim([55 105]); xlim([1 totalRounds]);
legend('Alive Node Ratio', 'Location', 'southwest');

%% -- Subplot 2: Energy Efficiency --
subplot(3,1,2);
hold on; grid on;

fill([11 25 25 11], [50 50 95 95], [1 0.9 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);
fill([25 36 36 25], [50 50 95 95], [0.9 1 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);

plot(roundAxis, energyEff, '-s', ...
     'Color', [0.85 0.4 0], 'LineWidth', 2.5, ...
     'MarkerSize', 5, 'MarkerFaceColor', [0.85 0.4 0]);

xline(11, 'r--', '', 'LineWidth', 1.5);
xline(22, 'r-',  '', 'LineWidth', 2);
xline(26, 'g--', '', 'LineWidth', 1.5, 'Color', [0 0.6 0]);

ylabel('Energy Efficiency (%)');
title('\bf Energy Efficiency', 'FontSize', 12);
ylim([50 95]); xlim([1 totalRounds]);
legend('Energy Efficiency', 'Location', 'southwest');

%% -- Subplot 3: Average Trust Score --
subplot(3,1,3);
hold on; grid on;

fill([11 22 22 11], [40 40 95 95], [1 0.9 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);
fill([22 31 31 22], [40 40 95 95], [0.9 1 0.9], ...
     'EdgeColor','none','FaceAlpha',0.5);

plot(roundAxis, trustScore, '-^', ...
     'Color', [0.5 0 0.8], 'LineWidth', 2.5, ...
     'MarkerSize', 5, 'MarkerFaceColor', [0.5 0 0.8]);

% Horizontal threshold line
yline(50, 'k:', 'Isolation Threshold (Trust=0.4)', ...
      'LabelHorizontalAlignment','left', 'FontSize', 9);

xline(11, 'r--', '', 'LineWidth', 1.5);
xline(22, 'r-',  '', 'LineWidth', 2);
xline(26, 'g--', '', 'LineWidth', 1.5, 'Color', [0 0.6 0]);

ylabel('Avg Trust Score (%)');
xlabel('Simulation Round');
title('\bf Average Network Trust Score', 'FontSize', 12);
ylim([40 95]); xlim([1 totalRounds]);
legend('Trust Score','Isolation Threshold','Location','southwest');

%% -- Main title
sgtitle({'\bf PERFORMANCE ANALYSIS: Secure Fog Protocol Under Cyberattack', ...
         'Red Zone = Attack Period  |  Green Zone = Recovery  |  Post-26 = Secured'}, ...
        'FontSize', 13, 'Color', [0.1 0.1 0.4]);

drawnow;
disp('=== STEP 7: Performance Analysis Graph ===');
disp(' ');
disp('========================================');
disp(' SIMULATION COMPLETE!');
disp(' Summary:');
disp(sprintf('  Nodes Deployed       : %d', numNodes));
disp(sprintf('  Clusters Formed      : %d', numClusters));
disp(sprintf('  Fog Nodes Selected   : %d', numFogNodes));
disp(sprintf('  Malicious Nodes      : %d', numMalicious));
disp(sprintf('  Detected Malicious   : %d', length(detectedMalicious)));
disp('  Cloud Backup         : ACTIVATED');
disp('  Network Status       : SECURED');
disp('========================================');