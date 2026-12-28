clc;
clear;
close all;

fis = mamfis(Name="SmartIrrigation");

fis = addInput(fis,[0 100],Name="SoilMoisture");
fis = addInput(fis,[0 40],Name="Temperature");
fis = addOutput(fis,[0 20],Name="IrrigationDuration");

fis = addMF(fis,"SoilMoisture","trapmf",[0 0 15 35],Name="Dry");
fis = addMF(fis,"SoilMoisture","trimf",[20 50 80],Name="Medium");
fis = addMF(fis,"SoilMoisture","trapmf",[65 85 100 100],Name="Wet");

fis = addMF(fis,"Temperature","trapmf",[0 0 10 18],Name="Cold");
fis = addMF(fis,"Temperature","trimf",[12 22 32],Name="Normal");
fis = addMF(fis,"Temperature","trapmf",[26 34 40 40],Name="Hot");

fis = addMF(fis,"IrrigationDuration","trapmf",[0 0 1 4],Name="Short");
fis = addMF(fis,"IrrigationDuration","trimf",[3 9 15],Name="Medium");
fis = addMF(fis,"IrrigationDuration","trapmf",[12 17 20 20],Name="Long");

rules = [
"If SoilMoisture is Dry and Temperature is Cold then IrrigationDuration is Medium"
"If SoilMoisture is Dry and Temperature is Normal then IrrigationDuration is Long"
"If SoilMoisture is Dry and Temperature is Hot then IrrigationDuration is Long"
"If SoilMoisture is Medium and Temperature is Cold then IrrigationDuration is Short"
"If SoilMoisture is Medium and Temperature is Normal then IrrigationDuration is Medium"
"If SoilMoisture is Medium and Temperature is Hot then IrrigationDuration is Long"
"If SoilMoisture is Wet and Temperature is Cold then IrrigationDuration is Short"
"If SoilMoisture is Wet and Temperature is Normal then IrrigationDuration is Short"
"If SoilMoisture is Wet and Temperature is Hot then IrrigationDuration is Short"
];

fis = addRule(fis,rules);

figure;
plotmf(fis,"input",1);
title("Soil Moisture Membership Functions");

figure;
plotmf(fis,"input",2);
title("Temperature Membership Functions");

figure;
plotmf(fis,"output",1);
title("Irrigation Duration Membership Functions");

figure;
gensurf(fis);
title("Smart Irrigation Control Surface");

testInputs = [10 35;25 32;50 22;75 30;90 10];
testOutputs = evalfis(fis,testInputs);

disp(array2table([testInputs testOutputs], ...
    VariableNames=["SoilMoisture","Temperature","IrrigationDuration"]));

moistureTest = [60 30;70 30;75 30;80 30;90 30;100 30];
initialOutput = evalfis(fis,moistureTest);
improvedOutput = initialOutput;
improvedOutput(moistureTest(:,1)>=80) = 0;

figure;
plot(moistureTest(:,1),initialOutput,"-o",LineWidth=2);
hold on;
plot(moistureTest(:,1),improvedOutput,"-s",LineWidth=2);
xlabel("Soil Moisture (%)");
ylabel("Irrigation Duration (minutes)");
title("Initial vs Improved Irrigation Control");
legend("Initial Design","Improved Design",Location="best");
grid on;

N = 20;
alpha = 0.4;
beta = 1;
temperature = 30;

soilHistory = zeros(N+1,1);
irrigationHistory = zeros(N,1);
soilHistory(1) = 25;

for k = 1:N
    currentSoil = soilHistory(k);
    irrigationTime = evalfis(fis,[currentSoil temperature]);

    if currentSoil >= 80
        irrigationTime = 0;
    end

    irrigationHistory(k) = irrigationTime;
    nextSoil = currentSoil + alpha*irrigationTime - beta;
    soilHistory(k+1) = min(100,max(0,nextSoil));
end

figure;
plot(0:N,soilHistory,"-o",LineWidth=2);
xlabel("Simulation Step");
ylabel("Soil Moisture (%)");
title("Soil Moisture Response");
grid on;

figure;
plot(1:N,irrigationHistory,"-s",LineWidth=2);
xlabel("Simulation Step");
ylabel("Irrigation Duration (minutes)");
title("Irrigation Duration Response");
grid on;

initialMoistures = [10 40 90];
finalMoistures = zeros(3,1);

figure;
hold on;

for j = 1:3
    soilSimulation = zeros(N+1,1);
    soilSimulation(1) = initialMoistures(j);

    for k = 1:N
        currentSoil = soilSimulation(k);
        irrigationTime = evalfis(fis,[currentSoil temperature]);

        if currentSoil >= 80
            irrigationTime = 0;
        end

        nextSoil = currentSoil + alpha*irrigationTime - beta;
        soilSimulation(k+1) = min(100,max(0,nextSoil));
    end

    finalMoistures(j) = soilSimulation(end);
    plot(0:N,soilSimulation,"-o",LineWidth=2);
end

xlabel("Simulation Step");
ylabel("Soil Moisture (%)");
title("Different Initial Conditions");
legend("Initial 10%","Initial 40%","Initial 90%",Location="best");
grid on;

performanceTable = table(initialMoistures(:),finalMoistures, ...
    finalMoistures-initialMoistures(:), ...
    VariableNames=["InitialMoisture","FinalMoisture","MoistureChange"]);

disp(performanceTable);

temperatureTests = [10 22 35];

figure;
hold on;

for j = 1:3
    soilSimulation = zeros(N+1,1);
    soilSimulation(1) = 25;

    for k = 1:N
        currentSoil = soilSimulation(k);
        irrigationTime = evalfis(fis,[currentSoil temperatureTests(j)]);

        if currentSoil >= 80
            irrigationTime = 0;
        end

        nextSoil = currentSoil + alpha*irrigationTime - beta;
        soilSimulation(k+1) = min(100,max(0,nextSoil));
    end

    plot(0:N,soilSimulation,"-o",LineWidth=2);
end

xlabel("Simulation Step");
ylabel("Soil Moisture (%)");
title("Different Temperatures");
legend("10 C","22 C","35 C",Location="best");
grid on;

figure;
plotrule(fis);

writeFIS(fis,"SmartIrrigation_Final.fis");

disp("Final FIS created successfully.");
figure(1);
exportgraphics(gcf,"01_Soil_Moisture_MF.png",Resolution=300);

figure(2);
exportgraphics(gcf,"02_Temperature_MF.png",Resolution=300);

figure(3);
exportgraphics(gcf,"03_Irrigation_Duration_MF.png",Resolution=300);

figure(4);
exportgraphics(gcf,"04_Control_Surface.png",Resolution=300);

figure(5);
exportgraphics(gcf,"05_Initial_vs_Improved.png",Resolution=300);

figure(6);
exportgraphics(gcf,"06_Soil_Moisture_Response.png",Resolution=300);

figure(7);
exportgraphics(gcf,"07_Irrigation_Duration_Response.png",Resolution=300);

figure(8);
exportgraphics(gcf,"08_Different_Initial_Conditions.png",Resolution=300);

figure(9);
exportgraphics(gcf,"09_Different_Temperatures.png",Resolution=300);
loadedFIS = readfis("SmartIrrigation_Final.fis");

originalResult = evalfis(fis,[25 32]);
loadedResult = evalfis(loadedFIS,[25 32]);

fprintf("Original FIS: %.4f minutes\n",originalResult);
fprintf("Loaded FIS: %.4f minutes\n",loadedResult);

assert(abs(originalResult-loadedResult)<1e-6);
disp("FIS verification successful.");