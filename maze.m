clear;
clear all;
clc;
%% 创建迷宫矩阵
n = 21;  % 迷宫矩阵维数n
ditu = ones(n,n);  % 新建一个全为1的n*n维迷宫矩阵
%下面设置环境中的障碍物
ditu(2:5,17)=-50;
ditu(7,14:18)=-50;
ditu(9,4:7)=-50;
ditu(3:15,11)=-50;
ditu(12:14,13)=-50;
ditu(14,14:18)=-50;
ditu(15:16,16)=-50;
ditu(3:10,19)=-50;
ditu(6:10,7)=-50;
ditu(9:10,2)=-50;
ditu(15:17,7)=-50;
ditu(10,3:7)=-50;
ditu(13,5:8)=-50;
ditu(6:8,4)=-50;
ditu(2:5,3)=-50;
ditu(12:18,4)=-50;
ditu(1:4,9)=-50;
ditu(19:20,10)=-50;
ditu(11,13:17)=-50;
ditu(17,6:11)=-50;
ditu(11:7,13)=-50;
ditu(18:17,20)=-50;
ditu(15,6:8)=-50;
ditu(14,15:19)=-50;
ditu(1,1:21)=-50;
ditu(2:20,1)=-50;
ditu(21,1:21)=-50;
ditu(1:20,21)=-50;
ditu(7,12)=-50;

% 确定起点和终点的x,y坐标
Start_point_x = 1;  
Start_point_y = 20;
End_point_x = 20;
End_point_y = 1;
ditu(Start_point_x ,Start_point_y ) = 20; % 起点
ditu(End_point_x,End_point_y) = 20; % 终点
% 展示迷宫地图
imagesc(ditu)% imagesc()函数将迷宫矩阵中的元素按数值大小转化为不同颜色
title('迷宫地图');
text(Start_point_y ,Start_point_x ,'起','HorizontalAlignment','center')%起点标注
text(End_point_y,End_point_x,'终','HorizontalAlignment','center')%终点
axis equal
axis off

ditu(Start_point_x ,Start_point_y ) = 1;
% 输出迷宫矩阵大小
Size = n*n;
fprintf('迷宫矩阵大小: %d\n',Size)

%% 构造奖励矩阵reward
% 根据迷宫矩阵构造Size*Size的奖励矩阵
reward=zeros(Size);
for i=1:Size
    reward(i,:) = reshape(ditu',1,Size);  
end

%此处将不在周围的不可达的点奖励设置为负无穷（解决跳跃问题）
%但是此处将左右边界连接视为通路（即可直接从迷宫右边界直接跳到左边界）
for i=1:Size
    for j=1:Size
        if j~=i-n  && j~=i+n  && j~=i-1 && j~=i+1%可达的点只有上下左右四点
            reward(i,j) = -Inf;
        end    
    end
end

%遍历左边界点,使左右边界标号连续点不可达
for i=1:n:Size
    for j=1:i+n
        if j==i+n-1 || j==i-1 || j==i-n-1
            reward(i,j) = -Inf;
            reward(j,i) = -Inf;
        end
    end
end

%% 贝尔曼方程计算Q值并获得Q值表
Q = zeros(size(reward));  %创建Q值表
%初始参数设置
alpha = 0.6; %学习率
gamma = 0.9; %折扣因子
number = 50; %迭代次数
start = (Start_point_x-1)*n + Start_point_y;%起点
fin = (End_point_x - 1)*n + End_point_y;%终点
TotalSteps = 400;%自设最短路径，后面根据实际值更改
tempP =zeros(TotalSteps,1);%临时路径存储
len = zeros(1,number); %存储每次迭代路径长度

% 循环迭代
for i = 1:number
    s = start; %初始状态s为起点
    while(1)       
        % 返回奖励矩阵中当前状态可达点,ActAll存储下一个动作的所有可能
        ActAll = find(reward(s,:)>0);
        % 在所有可能动作中随机选择下一个动作
        a = ActAll(randi([1 length(ActAll)]));
        % 寻找下下个动作的所有可能，用于计算未来价值
        ActAll = find(reward(a,:)>=0);       
        % 找出在给定新的状态和行动下未来最大的奖励
        max_q = 0;
        mq=max(Q(a,:));%未来最大奖励
        max_q = max(max_q,mq);         
        % 利用贝尔曼方程更新Q值
        Q(s,a) = Q(s,a) + alpha*(reward(s,a) + gamma*max_q - Q(s,a));
        if(s == fin)%遍历到终点停止计算Q值
            break;
        end                   
    % 把动作到达的下一设置为当前状态
    s = a;
    end
    
    if i<=number %迭代次数number
        %% 使用Q-learning算法来进行路径规划
        state = start;  %第一次搜索起点为start
        path = [];  %初始化路径记录path
        move = 0;
        % 循环迭代直至找到终点Goal
        while(move~=fin)
            % 从起点开始搜索
           e=0.01;%探索概率
           %小于探索概率随机选择路径为下一步
            if rand()<e
                temp=[];%编号存储
                temp2=[];%Q值存储
                for j =1:Size
                    if Q(state,j)>0
                        temp=[temp,j];%temp存储所有可达路径编号
                        temp2=[temp2,Q(state,j)];%存储所有可达路径Q值
                    end
                    temp(find(temp==max(temp2)))=[];%去除最大值
                    if isempty(temp)
                        [~,move] = max(Q(state,:));%若只有一个点可达，则只有一个选择（贪婪算法）
                    else
                        if j==Size
                            rands = find(Q(state,temp(randi(numel(temp),1,1)))==Q(state,:));%随机选择一条其它路径
                            move = rands;
                        end
                    end
                end
            else
                [~,move] = max(Q(state,:));%大于探索概率则选择Q值最大为下一步
            end
            step = 2;
            while ismember(move,path)%判断下一步的点move是否在已走过的path中，若在则进行以下程序避免循环路径
                [~,x] = sort(Q(state,:),'descend');%降序排列起始点对于所有点q值，并返回点的序号
                move = x(step);%下一步选择q值第二大点的标号，因为q值第一大的点已经走过，避免走回头路
                step = step + 1;
            end
            % 加上下一个动作到路径中
            path = [path,move];  %将移动添加到走过的路径中path
            state = move; %将此次移动作为下一次的的搜索起点
        end

        %% 输出本次迭代的最短路径和最短路径步数，存储最短路径
        if length(path) < TotalSteps
            TotalSteps = length(path);
        end
        for k=2:length(path)
            len(i) = len(i) +1;
        end
        fprintf('第%d次迭代路径长：%.1f\n',i,len(i)) 
    end
    if length(path)<length(tempP)
        pathfin = path;%存储最短路径
    end
    tempP=path;
end

%% 绘制最终路径
drawpath=zeros(n,n);%存放绘图路径
for i=1:length(pathfin)
        drawpath(pathfin(i))=50;%将经过的路径值设为50
end
drawpath=drawpath';
final=ditu+drawpath;%地图与路径显示
final(Start_point_x ,Start_point_y) = final(End_point_x,End_point_y);%起止点颜色设置
figure(2)
imagesc(final)%绘制迷宫与路径
hold on;
text(Start_point_y ,Start_point_x ,'起','HorizontalAlignment','center')
text(End_point_y,End_point_x,'终','HorizontalAlignment','center')
axis equal%迷宫横纵比例显示相等
hold off
txt =['路径长',length(pathfin)];
title(['最优路径(路径长：',num2str(length(pathfin)),')'])
axis off%不显示坐标轴

%% Q learning算法规划的路径长度变化趋势
figure;
plot(1:number,len,'-');
title('Q-learning算法规划路径长度变化趋势');
hold on



