function [field] = mazeProduce(~ )

% MATLAB 绘制栅格地图的核心函数和思想
% colormap：为栅格地图创建自定义颜色。如黄色栅格代表的起点，红色栅格代表的终点,黑色栅格代表的障碍物
% sub2ind：将行列索引转为线性索引  ind2sub：将线性索引转为行列索引
% image：利用colormap建立的颜色图，将数组信息显示为图像

clc
clear
close all   

%% 构建栅格地图场景
% 栅格地图界面大小：行数和列数
rows=21;
cols=21;
% 定义栅格地图的全域，并初始化空白地图
startPos=20;
goalPos=400;
field = ones(rows,cols);

% 障碍物区域
obsRate = 0.3;%障碍物占比
obsNum  = floor(rows * cols * obsRate); % 计算障碍物个数
obsIndex = randi([1,rows*cols],obsNum,1);%随机设置障碍物
field(obsIndex) = -50;%将障碍物的颜色设为2

% 起始点和目标点
%startPos = 3;
%goalPos = rows * cols ;
field(startPos) = 20;
field(goalPos) = 20;
