package com.cloudscheduler.algorithm;

import com.cloudscheduler.model.CloudNode;
import java.util.*;

/**
 * Multi-Objective NSGA-II Algorithm for Cloud Task Scheduling
 * Optimizes: Execution Time, Cost, Load Balance
 */
public class NSGAIIAlgorithm {

    private static final int POPULATION_SIZE = 50;
    private static final int MAX_GENERATIONS = 100;
    private static final double CROSSOVER_RATE = 0.8;
    private static final double MUTATION_RATE = 0.1;

    private List<CloudNode> cloudNodes;
    private double taskSize;
    private double taskBudget;
    private Random random = new Random();

    // Each chromosome: array of node assignments (indices into cloudNodes list)
    // Objectives: [executionTime, cost, loadImbalance]

    public NSGAIIAlgorithm(List<CloudNode> cloudNodes, double taskSize, double taskBudget) {
        this.cloudNodes = cloudNodes;
        this.taskSize = taskSize;
        this.taskBudget = taskBudget;
    }

    /** Main NSGA-II run - returns best solution (node index) */
    public NSGAResult optimize() {
        if (cloudNodes == null || cloudNodes.isEmpty()) return null;

        // Initialize population
        List<int[]> population = initializePopulation();
        List<double[]> objectives = evaluatePopulation(population);

        List<GenerationStat> stats = new ArrayList<>();

        for (int gen = 0; gen < MAX_GENERATIONS; gen++) {
            // Non-dominated sorting
            List<List<Integer>> fronts = nonDominatedSort(objectives);

            // Crowding distance
            List<double[]> crowdingDistances = computeCrowdingDistances(objectives, fronts);

            // Selection → offspring via tournament
            List<int[]> offspring = new ArrayList<>();
            while (offspring.size() < POPULATION_SIZE) {
                int p1 = tournamentSelect(population, objectives, crowdingDistances);
                int p2 = tournamentSelect(population, objectives, crowdingDistances);
                int[] child = crossover(population.get(p1), population.get(p2));
                mutate(child);
                offspring.add(child);
            }

            // Combine parent + offspring
            List<int[]> combined = new ArrayList<>(population);
            combined.addAll(offspring);
            List<double[]> combinedObj = evaluatePopulation(combined);

            // Select next generation
            List<List<Integer>> newFronts = nonDominatedSort(combinedObj);
            List<double[]> newCDs = computeCrowdingDistances(combinedObj, newFronts);

            List<int[]> newPop = new ArrayList<>();
            List<double[]> newObj = new ArrayList<>();
            for (List<Integer> front : newFronts) {
                if (newPop.size() + front.size() <= POPULATION_SIZE) {
                    for (int idx : front) {
                        newPop.add(combined.get(idx));
                        newObj.add(combinedObj.get(idx));
                    }
                } else {
                    // Sort by crowding distance descending
                    front.sort((a, b) -> Double.compare(newCDs.get(b)[0], newCDs.get(a)[0]));
                    for (int idx : front) {
                        if (newPop.size() >= POPULATION_SIZE) break;
                        newPop.add(combined.get(idx));
                        newObj.add(combinedObj.get(idx));
                    }
                    break;
                }
            }

            population = newPop;
            objectives = newObj;

            // Record stats
            GenerationStat stat = new GenerationStat();
            stat.generation = gen + 1;
            stat.bestExecTime = objectives.stream().mapToDouble(o -> o[0]).min().orElse(0);
            stat.bestCost = objectives.stream().mapToDouble(o -> o[1]).min().orElse(0);
            stat.bestLoadBalance = objectives.stream().mapToDouble(o -> o[2]).min().orElse(0);
            stat.paretoFrontSize = newFronts.isEmpty() ? 0 : newFronts.get(0).size();
            stats.add(stat);
        }

        // Pick best from Pareto front (min sum of normalized objectives)
        int bestIdx = selectBestSolution(objectives);
        int bestNodeIndex = population.get(bestIdx)[0] % cloudNodes.size();

        NSGAResult result = new NSGAResult();
        result.bestNodeIndex = bestNodeIndex;
        result.bestNode = cloudNodes.get(bestNodeIndex);
        result.executionTime = objectives.get(bestIdx)[0];
        result.cost = objectives.get(bestIdx)[1];
        result.loadBalance = objectives.get(bestIdx)[2];
        result.paretoRank = 1;
        result.generationStats = stats;
        return result;
    }

    private List<int[]> initializePopulation() {
        List<int[]> pop = new ArrayList<>();
        for (int i = 0; i < POPULATION_SIZE; i++) {
            pop.add(new int[]{random.nextInt(cloudNodes.size())});
        }
        return pop;
    }

    private List<double[]> evaluatePopulation(List<int[]> population) {
        List<double[]> objectives = new ArrayList<>();
        for (int[] chromosome : population) {
            objectives.add(evaluate(chromosome));
        }
        return objectives;
    }

    private double[] evaluate(int[] chromosome) {
        int nodeIdx = chromosome[0] % cloudNodes.size();
        CloudNode node = cloudNodes.get(nodeIdx);

        double cpuAvail = node.getCpuCapacity() - node.getCpuUsed();
        if (cpuAvail <= 0) cpuAvail = 1;

        // Objective 1: Execution Time (ms) = taskSize / available_cpu * bandwidth_factor
        double execTime = (taskSize / cpuAvail) * (1000.0 / Math.max(node.getBandwidth(), 1));

        // Objective 2: Cost = taskSize * costPerUnit
        double cost = taskSize * node.getCostPerUnit();

        // Objective 3: Load Imbalance = current load score (higher = worse)
        double loadImbalance = node.getLoadScore();

        return new double[]{execTime, cost, loadImbalance};
    }

    private List<List<Integer>> nonDominatedSort(List<double[]> objectives) {
        int n = objectives.size();
        int[] domCount = new int[n];
        List<List<Integer>> dominated = new ArrayList<>();
        for (int i = 0; i < n; i++) dominated.add(new ArrayList<>());

        List<List<Integer>> fronts = new ArrayList<>();
        List<Integer> firstFront = new ArrayList<>();

        for (int i = 0; i < n; i++) {
            for (int j = 0; j < n; j++) {
                if (i == j) continue;
                if (dominates(objectives.get(i), objectives.get(j))) {
                    dominated.get(i).add(j);
                } else if (dominates(objectives.get(j), objectives.get(i))) {
                    domCount[i]++;
                }
            }
            if (domCount[i] == 0) firstFront.add(i);
        }
        fronts.add(firstFront);

        int fi = 0;
        while (!fronts.get(fi).isEmpty()) {
            List<Integer> nextFront = new ArrayList<>();
            for (int i : fronts.get(fi)) {
                for (int j : dominated.get(i)) {
                    domCount[j]--;
                    if (domCount[j] == 0) nextFront.add(j);
                }
            }
            fi++;
            fronts.add(nextFront);
        }
        return fronts;
    }

    private boolean dominates(double[] a, double[] b) {
        boolean better = false;
        for (int i = 0; i < a.length; i++) {
            if (a[i] > b[i]) return false;
            if (a[i] < b[i]) better = true;
        }
        return better;
    }

    private List<double[]> computeCrowdingDistances(List<double[]> objectives, List<List<Integer>> fronts) {
        int n = objectives.size();
        List<double[]> distances = new ArrayList<>();
        for (int i = 0; i < n; i++) distances.add(new double[]{0.0});

        for (List<Integer> front : fronts) {
            if (front.size() <= 2) {
                for (int i : front) distances.get(i)[0] = Double.MAX_VALUE;
                continue;
            }
            int objCount = objectives.get(0).length;
            for (int obj = 0; obj < objCount; obj++) {
                final int o = obj;
                front.sort((a, b) -> Double.compare(objectives.get(a)[o], objectives.get(b)[o]));
                distances.get(front.get(0))[0] = Double.MAX_VALUE;
                distances.get(front.get(front.size()-1))[0] = Double.MAX_VALUE;
                double range = objectives.get(front.get(front.size()-1))[o] - objectives.get(front.get(0))[o];
                if (range == 0) continue;
                for (int i = 1; i < front.size()-1; i++) {
                    distances.get(front.get(i))[0] += (objectives.get(front.get(i+1))[o] - objectives.get(front.get(i-1))[o]) / range;
                }
            }
        }
        return distances;
    }

    private int tournamentSelect(List<int[]> pop, List<double[]> objectives, List<double[]> distances) {
        int a = random.nextInt(pop.size());
        int b = random.nextInt(pop.size());
        return distances.get(a)[0] >= distances.get(b)[0] ? a : b;
    }

    private int[] crossover(int[] p1, int[] p2) {
        if (random.nextDouble() < CROSSOVER_RATE) {
            return new int[]{(p1[0] + p2[0]) / 2};
        }
        return random.nextBoolean() ? p1.clone() : p2.clone();
    }

    private void mutate(int[] chromosome) {
        if (random.nextDouble() < MUTATION_RATE) {
            chromosome[0] = random.nextInt(cloudNodes.size());
        }
    }

    private int selectBestSolution(List<double[]> objectives) {
        double[] max = new double[3];
        for (double[] obj : objectives) {
            for (int i = 0; i < 3; i++) max[i] = Math.max(max[i], obj[i]);
        }
        int best = 0;
        double bestScore = Double.MAX_VALUE;
        for (int i = 0; i < objectives.size(); i++) {
            double score = 0;
            for (int j = 0; j < 3; j++) score += (max[j] > 0 ? objectives.get(i)[j] / max[j] : 0);
            if (score < bestScore) { bestScore = score; best = i; }
        }
        return best;
    }

    // ========== Inner Classes ==========

    public static class NSGAResult {
        public int bestNodeIndex;
        public CloudNode bestNode;
        public double executionTime;
        public double cost;
        public double loadBalance;
        public int paretoRank;
        public List<GenerationStat> generationStats;
    }

    public static class GenerationStat {
        public int generation;
        public double bestExecTime;
        public double bestCost;
        public double bestLoadBalance;
        public int paretoFrontSize;
    }
}
